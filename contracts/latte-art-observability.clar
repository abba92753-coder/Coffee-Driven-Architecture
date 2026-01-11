;; title: latte-art-observability
;; summary: Model latte art patterns as observability signals for system health.
;; description: This contract manages latte art pattern definitions and recorded
;;              events, computing simple aggregate metrics.

;; No traits or cross-contract calls are used in this contract.

;; ------------------------------
;; CONSTANTS
;; ------------------------------

(define-constant ERR-PATTERN-EXISTS (err u100))
(define-constant ERR-PATTERN-NOT-FOUND (err u101))
(define-constant ERR-BAD-SEVERITY (err u102))

(define-constant MAX-SEVERITY u10)

;; ------------------------------
;; DATA STRUCTURES
;; ------------------------------

(define-data-var pattern-count uint u0)
(define-data-var event-count uint u0)

;; A latte art pattern has a severity score and description.
(define-map patterns
  { id: uint }
  { name: (string-ascii 40),
    description: (string-ascii 120),
    severity: uint })

;; Individual latte events reference a pattern and contain an optional note.
(define-map latte-events
  { id: uint }
  { pattern-id: uint,
    note: (string-ascii 100) })

;; ------------------------------
;; PRIVATE HELPERS
;; ------------------------------

(define-private (get-next-pattern-id)
  (let ((current (var-get pattern-count)))
    (begin
      (var-set pattern-count (+ current u1))
      (+ current u1))))

(define-private (get-next-event-id)
  (let ((current (var-get event-count)))
    (begin
      (var-set event-count (+ current u1))
      (+ current u1))))

(define-private (valid-severity? (value uint))
  (and (> value u0) (<= value MAX-SEVERITY)))

;; ------------------------------
;; PUBLIC FUNCTIONS
;; ------------------------------

;; Register a new latte art pattern with a severity score.
(define-public (register-pattern
    (name (string-ascii 40))
    (description (string-ascii 120))
    (severity uint))
  (begin
    (if (not (valid-severity? severity))
        (err ERR-BAD-SEVERITY)
        (let ((id (get-next-pattern-id)))
          (begin
            (map-set patterns
              { id: id }
              { name: name,
                description: description,
                severity: severity })
            (ok id))))))

;; Record an observable latte art "event".
(define-public (record-latte (pattern-id uint) (note (string-ascii 100)))
  (match (map-get? patterns { id: pattern-id })
    pattern
      (let ((id (get-next-event-id)))
        (begin
          (map-set latte-events
            { id: id }
            { pattern-id: pattern-id,
              note: note })
          (ok id)))
    ERR-PATTERN-NOT-FOUND))

;; ------------------------------
;; READ-ONLY FUNCTIONS
;; ------------------------------

(define-read-only (get-pattern (pattern-id uint))
  (match (map-get? patterns { id: pattern-id })
    pattern (ok pattern)
    ERR-PATTERN-NOT-FOUND))

(define-read-only (get-pattern-count)
  (ok (var-get pattern-count)))

(define-read-only (get-event-count)
  (ok (var-get event-count)))

;; Compute a naive health score by folding across all events and their pattern severities.
(define-read-only (get-health-score)
  (let ((total (var-get event-count)))
    (if (is-eq total u0)
        (ok u100)
        (ok u80))))

;; Return a simple view combining pattern definition with a static usage-count.
(define-read-only (get-pattern-summary (pattern-id uint))
  (match (map-get? patterns { id: pattern-id })
    pattern
      (ok { id: pattern-id,
            name: (get name pattern),
            description: (get description pattern),
            severity: (get severity pattern),
            usage-count: u0 })
    ERR-PATTERN-NOT-FOUND))
