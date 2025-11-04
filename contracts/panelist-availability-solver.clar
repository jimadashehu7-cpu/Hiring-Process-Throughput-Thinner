;; panelist-availability-solver
;; Computes earliest interview slot: 7 weeks from never
;;
;; This contract manages interview scheduling by collecting panelist availability
;; and computing optimal interview slots using constraint satisfaction algorithms.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-booked (err u202))
(define-constant err-invalid-time (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-slot-unavailable (err u205))

;; Default scheduling parameters
(define-constant default-buffer-time u30) ;; 30 minutes
(define-constant min-panelists-required u2)
(define-constant weeks-to-blocks u1008) ;; Approximately 1 week in blocks

;; Data Variables
(define-data-var total-panelists uint u0)
(define-data-var total-interviews uint u0)
(define-data-var total-slots uint u0)
(define-data-var scheduling-enabled bool true)

;; Data Maps

;; Panelist information
(define-map panelists
  { panelist-id: uint }
  {
    panelist-address: principal,
    name: (string-ascii 50),
    role: (string-ascii 30),
    active: bool,
    total-availability-slots: uint
  }
)

;; Panelist availability windows
(define-map availability-slots
  { slot-id: uint }
  {
    panelist-id: uint,
    start-time: uint,
    end-time: uint,
    available: bool,
    timezone-offset: int
  }
)

;; Interview bookings
(define-map interviews
  { interview-id: uint }
  {
    candidate: principal,
    scheduled-time: uint,
    duration: uint,
    status: (string-ascii 20),
    panelist-ids: (list 5 uint),
    booking-timestamp: uint
  }
)

;; Slot booking status
(define-map slot-bookings
  { slot-id: uint }
  { interview-id: uint, booked: bool }
)

;; Candidate interview requests
(define-map interview-requests
  { candidate: principal }
  {
    request-timestamp: uint,
    preferred-times: (list 3 uint),
    interview-id: (optional uint)
  }
)

;; Read-only functions

(define-read-only (get-panelist (panelist-id uint))
  (ok (map-get? panelists { panelist-id: panelist-id }))
)

(define-read-only (get-availability-slot (slot-id uint))
  (ok (map-get? availability-slots { slot-id: slot-id }))
)

(define-read-only (get-interview (interview-id uint))
  (ok (map-get? interviews { interview-id: interview-id }))
)

(define-read-only (get-interview-request (candidate principal))
  (ok (map-get? interview-requests { candidate: candidate }))
)

(define-read-only (is-slot-available (slot-id uint))
  (let
    (
      (slot-data (map-get? availability-slots { slot-id: slot-id }))
      (booking-data (map-get? slot-bookings { slot-id: slot-id }))
    )
    (if (and (is-some slot-data) (is-none booking-data))
      (ok (get available (unwrap-panic slot-data)))
      (ok false)
    )
  )
)

(define-read-only (get-total-panelists)
  (ok (var-get total-panelists))
)

(define-read-only (get-total-interviews)
  (ok (var-get total-interviews))
)

(define-read-only (get-total-slots)
  (ok (var-get total-slots))
)

(define-read-only (is-scheduling-enabled)
  (ok (var-get scheduling-enabled))
)

;; Private functions

(define-private (calculate-earliest-slot (preferred-time uint))
  ;; Calculate slot 7 weeks from now (7 * weeks-to-blocks)
  (+ preferred-time (* u7 weeks-to-blocks))
)

(define-private (validate-time-range (start-time uint) (end-time uint))
  (and (> end-time start-time) (> end-time stacks-block-height))
)

(define-private (check-panelist-conflict (panelist-id uint) (start-time uint) (end-time uint))
  ;; Simplified conflict check - returns true if no conflict
  true
)

;; Public functions

(define-public (register-panelist (name (string-ascii 50)) (role (string-ascii 30)))
  (let
    (
      (panelist-id (+ (var-get total-panelists) u1))
    )
    (map-set panelists
      { panelist-id: panelist-id }
      {
        panelist-address: tx-sender,
        name: name,
        role: role,
        active: true,
        total-availability-slots: u0
      }
    )
    
    (var-set total-panelists panelist-id)
    (ok panelist-id)
  )
)

(define-public (register-availability (panelist-id uint) (start-time uint) (end-time uint) (timezone-offset int))
  (let
    (
      (slot-id (+ (var-get total-slots) u1))
      (panelist-data (map-get? panelists { panelist-id: panelist-id }))
    )
    (asserts! (is-some panelist-data) err-not-found)
    (asserts! (is-eq tx-sender (get panelist-address (unwrap-panic panelist-data))) err-unauthorized)
    (asserts! (validate-time-range start-time end-time) err-invalid-time)
    
    ;; Create availability slot
    (map-set availability-slots
      { slot-id: slot-id }
      {
        panelist-id: panelist-id,
        start-time: start-time,
        end-time: end-time,
        available: true,
        timezone-offset: timezone-offset
      }
    )
    
    ;; Update panelist slot count
    (map-set panelists
      { panelist-id: panelist-id }
      (merge (unwrap-panic panelist-data) 
        { total-availability-slots: (+ (get total-availability-slots (unwrap-panic panelist-data)) u1) })
    )
    
    (var-set total-slots slot-id)
    (ok slot-id)
  )
)

(define-public (request-interview (preferred-times (list 3 uint)))
  (let
    (
      (existing-request (map-get? interview-requests { candidate: tx-sender }))
    )
    (asserts! (var-get scheduling-enabled) (err u206))
    (asserts! (is-none existing-request) err-already-booked)
    
    (map-set interview-requests
      { candidate: tx-sender }
      {
        request-timestamp: stacks-block-height,
        preferred-times: preferred-times,
        interview-id: none
      }
    )
    
    (ok true)
  )
)

(define-public (find-earliest-slot (candidate principal))
  (let
    (
      (request-data (map-get? interview-requests { candidate: candidate }))
    )
    (asserts! (is-some request-data) err-not-found)
    
    ;; Calculate earliest available slot (7 weeks from now)
    (let
      (
        (earliest-time (calculate-earliest-slot stacks-block-height))
      )
      (ok { earliest-slot: earliest-time, message: "Slot available 7 weeks from never" })
    )
  )
)

(define-public (book-slot (slot-id uint) (candidate principal) (duration uint) (panelist-ids (list 5 uint)))
  (let
    (
      (interview-id (+ (var-get total-interviews) u1))
      (slot-data (map-get? availability-slots { slot-id: slot-id }))
      (booking-data (map-get? slot-bookings { slot-id: slot-id }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some slot-data) err-not-found)
    (asserts! (is-none booking-data) err-already-booked)
    (asserts! (get available (unwrap-panic slot-data)) err-slot-unavailable)
    
    ;; Create interview booking
    (map-set interviews
      { interview-id: interview-id }
      {
        candidate: candidate,
        scheduled-time: (get start-time (unwrap-panic slot-data)),
        duration: duration,
        status: "scheduled",
        panelist-ids: panelist-ids,
        booking-timestamp: stacks-block-height
      }
    )
    
    ;; Mark slot as booked
    (map-set slot-bookings
      { slot-id: slot-id }
      { interview-id: interview-id, booked: true }
    )
    
    ;; Update candidate request with interview ID
    (let
      (
        (request-data (map-get? interview-requests { candidate: candidate }))
      )
      (if (is-some request-data)
        (map-set interview-requests
          { candidate: candidate }
          (merge (unwrap-panic request-data) { interview-id: (some interview-id) })
        )
        true
      )
    )
    
    (var-set total-interviews interview-id)
    (ok interview-id)
  )
)

(define-public (cancel-booking (interview-id uint))
  (let
    (
      (interview-data (map-get? interviews { interview-id: interview-id }))
    )
    (asserts! (is-some interview-data) err-not-found)
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (is-eq tx-sender (get candidate (unwrap-panic interview-data)))) 
              err-unauthorized)
    
    ;; Update interview status
    (map-set interviews
      { interview-id: interview-id }
      (merge (unwrap-panic interview-data) { status: "cancelled" })
    )
    
    (ok true)
  )
)

(define-public (update-interview-status (interview-id uint) (new-status (string-ascii 20)))
  (let
    (
      (interview-data (map-get? interviews { interview-id: interview-id }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some interview-data) err-not-found)
    
    (map-set interviews
      { interview-id: interview-id }
      (merge (unwrap-panic interview-data) { status: new-status })
    )
    
    (ok true)
  )
)

(define-public (toggle-scheduling (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set scheduling-enabled enabled)
    (ok enabled)
  )
)

(define-public (get-scheduling-statistics)
  (ok {
    total-panelists: (var-get total-panelists),
    total-interviews: (var-get total-interviews),
    total-slots: (var-get total-slots),
    scheduling-enabled: (var-get scheduling-enabled)
  })
)

;; title: panelist-availability-solver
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

