;; ---------------------------------------------------------
;; token-escrow-vault.clar
;; A secure STX escrow vault for conditional transfers.
;; ---------------------------------------------------------

(define-data-var escrow-counter uint u0)

(define-map escrows
  { id: uint }
  {
    sender: principal,
    recipient: principal,
    amount: uint,
    released: bool
  }
)

;; ---------------------------------------------------------
;; PUBLIC FUNCTIONS
;; ---------------------------------------------------------

;; Create a new escrow and lock STX tokens into contract
(define-public (create-escrow (recipient principal) (amount uint))
  (begin
    (if (<= amount u0)
        (err u100) ;; Invalid amount
        (let
          (
            (escrow-id (+ (var-get escrow-counter) u1))
          )
          (begin
            (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
            (map-set escrows
              { id: escrow-id }
              {
                sender: tx-sender,
                recipient: recipient,
                amount: amount,
                released: false
              }
            )
            (var-set escrow-counter escrow-id)
            (ok escrow-id)
          )
        )
    )))

;; Release escrow to the intended recipient
(define-public (release-escrow (escrow-id uint))
  (let (
        (escrow (map-get? escrows { id: escrow-id }))
       )
    (match escrow
      entry
        (begin
          (if (not (is-eq tx-sender (get sender entry)))
              (err u101) ;; Only sender can release
              (if (get released entry)
                  (err u102) ;; Already released
                  (begin
                    (try! (stx-transfer? (get amount entry)
                                         (as-contract tx-sender)
                                         (get recipient entry)))
                    (map-set escrows
                      { id: escrow-id }
                      {
                        sender: (get sender entry),
                        recipient: (get recipient entry),
                        amount: (get amount entry),
                        released: true
                      }
                    )
                    (ok true)
                  )
              )
          )
        )
      (err u103) ;; Escrow not found
    )))

;; Cancel escrow and refund sender (only allowed if not released)
(define-public (cancel-escrow (escrow-id uint))
  (let (
        (escrow (map-get? escrows { id: escrow-id }))
       )
    (match escrow
      entry
        (begin
          (if (not (is-eq tx-sender (get sender entry)))
              (err u104) ;; Unauthorized
              (if (get released entry)
                  (err u105) ;; Cannot cancel after release
                  (begin
                    (try! (stx-transfer? (get amount entry)
                                         (as-contract tx-sender)
                                         (get sender entry)))
                    ;; Mark as released to prevent double actions
                    (map-set escrows
                      { id: escrow-id }
                      {
                        sender: (get sender entry),
                        recipient: (get recipient entry),
                        amount: (get amount entry),
                        released: true
                      }
                    )
                    (ok true)
                  )
              )
          )
        )
      (err u106) ;; Escrow not found
    )))

;; ---------------------------------------------------------
;; READ-ONLY HELPERS
;; ---------------------------------------------------------

(define-read-only (get-escrow (escrow-id uint))
  (map-get? escrows { id: escrow-id }))

(define-read-only (get-total-escrows)
  (var-get escrow-counter))
