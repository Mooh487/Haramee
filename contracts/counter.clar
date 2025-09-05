;; Counter Contract
;; A simple counter contract demonstrating best practices for Clarity development

;; Constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_AMOUNT (err u101))

;; Data Variables
(define-data-var counter uint u0)
(define-data-var contract-owner principal tx-sender)

;; Private Functions
(define-private (is-owner)
  (is-eq tx-sender (var-get contract-owner))
)

;; Public Functions

;; Get the current counter value
(define-read-only (get-counter)
  (var-get counter)
)

;; Get the contract owner
(define-read-only (get-owner)
  (var-get contract-owner)
)

;; Increment the counter by 1
(define-public (increment)
  (begin
    (var-set counter (+ (var-get counter) u1))
    (ok (var-get counter))
  )
)

;; Decrement the counter by 1 (only if counter > 0)
(define-public (decrement)
  (let ((current-counter (var-get counter)))
    (if (> current-counter u0)
      (begin
        (var-set counter (- current-counter u1))
        (ok (var-get counter))
      )
      (err u102) ;; ERR_COUNTER_AT_ZERO
    )
  )
)

;; Add a specific amount to the counter
(define-public (add (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (var-set counter (+ (var-get counter) amount))
    (ok (var-get counter))
  )
)

;; Reset counter to zero (only owner)
(define-public (reset)
  (begin
    (asserts! (is-owner) ERR_UNAUTHORIZED)
    (var-set counter u0)
    (ok u0)
  )
)

;; Set counter to a specific value (only owner)
(define-public (set-counter (new-value uint))
  (begin
    (asserts! (is-owner) ERR_UNAUTHORIZED)
    ;; Input validation: ensure new-value is reasonable (less than max uint)
    (asserts! (<= new-value u340282366920938463463374607431768211455) ERR_INVALID_AMOUNT)
    (var-set counter new-value)
    (ok new-value)
  )
)

;; Transfer ownership (only current owner)
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-owner) ERR_UNAUTHORIZED)
    ;; Input validation: ensure new-owner is not the current owner
    (asserts! (not (is-eq new-owner (var-get contract-owner))) ERR_INVALID_AMOUNT)
    (var-set contract-owner new-owner)
    (ok new-owner)
  )
)
