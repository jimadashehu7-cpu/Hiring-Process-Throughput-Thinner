;; resume-ocr-overfitter
;; Rejects humans for failing keyword k-nearest-neighbor vibes
;;
;; This contract implements an automated resume screening system using keyword matching
;; and k-nearest-neighbor classification to evaluate candidate resumes.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-insufficient-keywords (err u104))

;; Minimum threshold score for passing (0-100)
(define-constant min-passing-score u60)

;; Data Variables
(define-data-var total-candidates uint u0)
(define-data-var total-keywords uint u0)
(define-data-var screening-enabled bool true)

;; Data Maps

;; Candidate resume data
(define-map candidates
  { candidate-id: uint }
  {
    applicant: principal,
    resume-hash: (string-ascii 64),
    score: uint,
    status: (string-ascii 20),
    submission-timestamp: uint,
    keyword-matches: uint
  }
)

;; Keyword weights for screening algorithm
(define-map keywords
  { keyword-id: uint }
  {
    keyword: (string-ascii 50),
    weight: uint,
    category: (string-ascii 30),
    active: bool
  }
)

;; Track candidate applications by principal
(define-map candidate-applications
  { applicant: principal }
  { candidate-ids: (list 20 uint) }
)

;; Screening statistics
(define-map screening-stats
  { stat-type: (string-ascii 20) }
  { value: uint }
)

;; Read-only functions

(define-read-only (get-candidate (candidate-id uint))
  (ok (map-get? candidates { candidate-id: candidate-id }))
)

(define-read-only (get-candidate-score (candidate-id uint))
  (ok (get score (default-to 
    { applicant: tx-sender, resume-hash: "", score: u0, status: "not-found", 
      submission-timestamp: u0, keyword-matches: u0 }
    (map-get? candidates { candidate-id: candidate-id })
  )))
)

(define-read-only (get-screening-result (candidate-id uint))
  (let 
    (
      (candidate-data (map-get? candidates { candidate-id: candidate-id }))
    )
    (if (is-some candidate-data)
      (ok (get status (unwrap-panic candidate-data)))
      err-not-found
    )
  )
)

(define-read-only (get-keyword (keyword-id uint))
  (ok (map-get? keywords { keyword-id: keyword-id }))
)

(define-read-only (get-total-candidates)
  (ok (var-get total-candidates))
)

(define-read-only (get-total-keywords)
  (ok (var-get total-keywords))
)

(define-read-only (is-screening-enabled)
  (ok (var-get screening-enabled))
)

(define-read-only (get-min-passing-score)
  (ok min-passing-score)
)

(define-read-only (get-candidate-applications (applicant principal))
  (ok (map-get? candidate-applications { applicant: applicant }))
)

;; Private functions

(define-private (calculate-knn-score (keyword-matches uint) (total-keywords-count uint))
  (if (is-eq total-keywords-count u0)
    u0
    (/ (* keyword-matches u100) total-keywords-count)
  )
)

(define-private (determine-status (score uint))
  (if (>= score min-passing-score)
    "approved"
    "rejected"
  )
)

;; Public functions

(define-public (submit-resume (resume-hash (string-ascii 64)) (keyword-matches uint))
  (let
    (
      (candidate-id (+ (var-get total-candidates) u1))
      (keywords-count (var-get total-keywords))
      (calculated-score (calculate-knn-score keyword-matches keywords-count))
      (status (determine-status calculated-score))
    )
    (asserts! (var-get screening-enabled) (err u105))
    (asserts! (<= keyword-matches keywords-count) err-invalid-score)
    
    ;; Store candidate data
    (map-set candidates
      { candidate-id: candidate-id }
      {
        applicant: tx-sender,
        resume-hash: resume-hash,
        score: calculated-score,
        status: status,
        submission-timestamp: stacks-block-height,
        keyword-matches: keyword-matches
      }
    )
    
    ;; Update candidate count
    (var-set total-candidates candidate-id)
    
    ;; Update statistics
    (if (is-eq status "approved")
      (map-set screening-stats { stat-type: "approved" } 
        { value: (+ (default-to u0 (get value (map-get? screening-stats { stat-type: "approved" }))) u1) })
      (map-set screening-stats { stat-type: "rejected" } 
        { value: (+ (default-to u0 (get value (map-get? screening-stats { stat-type: "rejected" }))) u1) })
    )
    
    (ok { candidate-id: candidate-id, score: calculated-score, status: status })
  )
)

(define-public (add-keyword (keyword (string-ascii 50)) (weight uint) (category (string-ascii 30)))
  (let
    (
      (keyword-id (+ (var-get total-keywords) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> weight u0) (<= weight u100)) err-invalid-score)
    
    (map-set keywords
      { keyword-id: keyword-id }
      {
        keyword: keyword,
        weight: weight,
        category: category,
        active: true
      }
    )
    
    (var-set total-keywords keyword-id)
    (ok keyword-id)
  )
)

(define-public (update-keyword (keyword-id uint) (weight uint) (active bool))
  (let
    (
      (existing-keyword (map-get? keywords { keyword-id: keyword-id }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some existing-keyword) err-not-found)
    (asserts! (and (> weight u0) (<= weight u100)) err-invalid-score)
    
    (map-set keywords
      { keyword-id: keyword-id }
      (merge (unwrap-panic existing-keyword) { weight: weight, active: active })
    )
    
    (ok true)
  )
)

(define-public (toggle-screening (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set screening-enabled enabled)
    (ok enabled)
  )
)

(define-public (update-candidate-status (candidate-id uint) (new-status (string-ascii 20)))
  (let
    (
      (candidate-data (map-get? candidates { candidate-id: candidate-id }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some candidate-data) err-not-found)
    
    (map-set candidates
      { candidate-id: candidate-id }
      (merge (unwrap-panic candidate-data) { status: new-status })
    )
    
    (ok true)
  )
)

(define-public (get-screening-statistics)
  (ok {
    total-screened: (var-get total-candidates),
    approved: (default-to u0 (get value (map-get? screening-stats { stat-type: "approved" }))),
    rejected: (default-to u0 (get value (map-get? screening-stats { stat-type: "rejected" }))),
    active-keywords: (var-get total-keywords)
  })
)

;; title: resume-ocr-overfitter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

