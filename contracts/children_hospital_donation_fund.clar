;; title: children_hospital_donation_fund
;; version: 1.0.0
;; summary: Smart contract for Children Hospital Donation Fund

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-AMOUNT u402)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant MINIMUM-DONATION u1000000)

(define-data-var total-donations uint u0)
(define-data-var fund-active bool true)
(define-data-var hospital-name (string-ascii 100) "Children's Hope Hospital")

(define-map donations { donor: principal } { amount: uint, timestamp: uint, tx-id: uint })
(define-map campaigns { campaign-id: uint } { title: (string-ascii 50), goal: uint, raised: uint, active: bool })
(define-map campaign-counter { key: bool } { count: uint })

(define-public (donate (amount uint) (campaign-id uint))
  (let ((existing (map-get? donations { donor: tx-sender })))
    (if (< amount MINIMUM-DONATION)
      (err ERR-INVALID-AMOUNT)
      (if (not (var-get fund-active))
        (err u403)
        (begin
          (map-set donations { donor: tx-sender } { amount: amount, timestamp: burn-block-height, tx-id: campaign-id })
          (var-set total-donations (+ (var-get total-donations) amount))
          (ok amount)
        )
      )
    )
  )
)

(define-public (create-campaign (campaign-id uint) (title (string-ascii 50)) (goal uint))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err ERR-UNAUTHORIZED)
    (if (> goal u0)
      (begin
        (map-set campaigns { campaign-id: campaign-id } { title: title, goal: goal, raised: u0, active: true })
        (ok campaign-id)
      )
      (err ERR-INVALID-AMOUNT)
    )
  )
)

(define-public (contribute-to-campaign (campaign-id uint) (amount uint))
  (let ((campaign (map-get? campaigns { campaign-id: campaign-id })))
    (match campaign
      campaign-data
        (if (and (< amount MINIMUM-DONATION) (> amount u0))
          (err ERR-INVALID-AMOUNT)
          (begin
            (map-set campaigns { campaign-id: campaign-id } { title: (get title campaign-data), goal: (get goal campaign-data), raised: (+ (get raised campaign-data) amount), active: (get active campaign-data) })
            (var-set total-donations (+ (var-get total-donations) amount))
            (ok amount)
          )
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (close-fund)
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err ERR-UNAUTHORIZED)
    (begin
      (var-set fund-active false)
      (ok true)
    )
  )
)

(define-public (reopen-fund)
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err ERR-UNAUTHORIZED)
    (begin
      (var-set fund-active true)
      (ok true)
    )
  )
)

(define-read-only (get-total-donations)
  (var-get total-donations)
)

(define-read-only (get-donor-info (donor principal))
  (map-get? donations { donor: donor })
)

(define-read-only (get-campaign-details (campaign-id uint))
  (map-get? campaigns { campaign-id: campaign-id })
)
