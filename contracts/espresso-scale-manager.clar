;; title: espresso-scale-manager
;; summary: Manage horizontal scale targets for services based on espresso shot intensity.
;; description: This contract tracks registered services and derives a target replica count
;;              from recorded espresso shot events.

;; This contract is intentionally self-contained:
;; - no trait definitions or usage
;; - no cross-contract calls

;; ------------------------------
;; CONSTANTS
;; ------------------------------

(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-REGISTERED (err u409))
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))

;; maximum safe multiplier to avoid overflow-like behavior
(define-constant MAX-MULTIPLIER u10)

;; ------------------------------
;; DATA STRUCTURES
;; ------------------------------

;; A registered service has a human-readable name and a base replica count.
(define-data-var service-count uint u0)

(define-map services
  { id: uint }
  { name: (string-ascii 64),
    base-replicas: uint,
    owner: principal })

;; Espresso intensity events are stored per service and have a simple magnitude.
(define-map espresso-events
  { id: uint, event-id: uint }
  { shots: uint,
    note: (string-ascii 80) })

;; Track per-service event counts to assign monotonically increasing event ids.
(define-map event-counters
  { id: uint }
  { next-event-id: uint })

;; ------------------------------
;; HELPERS
;; ------------------------------

(define-private (is-owner (service-id uint) (caller principal))
  (match (map-get? services { id: service-id })
    service
      (is-eq caller (get owner service))
    false))

(define-private (get-next-service-id)
  (let ((current (var-get service-count)))
    (begin
      (var-set service-count (+ current u1))
      (+ current u1))))

(define-private (get-next-event-id (service-id uint))
  (match (map-get? event-counters { id: service-id })
    counter
      (let ((next (get next-event-id counter)))
        (begin
          (map-set event-counters { id: service-id } { next-event-id: (+ next u1) })
          next))
    (begin
      (map-set event-counters { id: service-id } { next-event-id: u2 })
      u1)))

(define-private (derive-multiplier (recent-shots uint))
  (if (<= recent-shots u1)
      u1
      (if (<= recent-shots u3)
          u2
          (if (<= recent-shots u6)
              u3
              MAX-MULTIPLIER))))

;; ------------------------------
;; PUBLIC FUNCTIONS
;; ------------------------------

;; Register a new service with a base replica count.
(define-public (register-service (name (string-ascii 64)) (base-replicas uint))
  (begin
    (if (is-eq base-replicas u0)
        (err ERR-INVALID-INPUT)
        (let ((new-id (get-next-service-id)))
          (begin
            (map-set services
              { id: new-id }
              { name: name,
                base-replicas: base-replicas,
                owner: tx-sender })
            (ok new-id))))))

;; Record an espresso shot event with an optional note.
(define-public (record-shot (service-id uint) (shots uint) (note (string-ascii 80)))
  (begin
    (if (or (is-eq shots u0) (> shots u50))
        (err ERR-INVALID-INPUT)
        (if (not (is-owner service-id tx-sender))
            (err ERR-NOT-AUTHORIZED)
            (match (map-get? services { id: service-id })
              service
                (let ((event-id (get-next-event-id service-id)))
                  (begin
                    (map-set espresso-events
                      { id: service-id, event-id: event-id }
                      { shots: shots, note: note })
                    (ok event-id)))
              (err ERR-NOT-FOUND))))))

;; ------------------------------
;; READ-ONLY FUNCTIONS
;; ------------------------------

;; Fetch metadata for a given service.
(define-read-only (get-service (service-id uint))
  (match (map-get? services { id: service-id })
    service (ok service)
    ERR-NOT-FOUND))

;; Compute a simple target replica count as a constant multiple of the base.
(define-read-only (get-scale-target (service-id uint))
  (match (map-get? services { id: service-id })
    service
      (let ((base (get base-replicas service)))
        (ok (* base u2)))
    ERR-NOT-FOUND))

;; Return the number of registered services.
(define-read-only (get-service-count)
  (ok (var-get service-count)))

;; ------------------------------
;; PRIVATE / INTERNAL HELPERS
;; ------------------------------

;; A tiny helper to demonstrate internal-only logic.
(define-private (clamp-shots (value uint))
  (if (> value u50) u50 value))
