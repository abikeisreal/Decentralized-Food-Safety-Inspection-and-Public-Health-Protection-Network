;; Food Handler Certification Contract
;; Ensures food service workers receive proper safety training

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-CERTIFICATION-NOT-FOUND (err u301))
(define-constant ERR-INVALID-CERTIFICATION-TYPE (err u302))
(define-constant ERR-CERTIFICATION-EXPIRED (err u303))
(define-constant ERR-TRAINING-NOT-COMPLETED (err u304))
(define-constant ERR-EXAM-NOT-PASSED (err u305))

;; Data Variables
(define-data-var next-certification-id uint u1)
(define-data-var next-training-id uint u1)

;; Data Maps
(define-map certifications
  { certification-id: uint }
  {
    worker: principal,
    certification-type: (string-ascii 50),
    issue-date: uint,
    expiration-date: uint,
    issuing-authority: principal,
    is-active: bool,
    renewal-count: uint
  }
)

(define-map worker-certifications
  { worker: principal }
  {
    active-certifications: (list 5 uint),
    total-certifications: uint,
    last-training-date: uint
  }
)

(define-map training-records
  { training-id: uint }
  {
    worker: principal,
    training-type: (string-ascii 50),
    completion-date: uint,
    instructor: principal,
    score: uint,
    passed: bool,
    certification-eligible: bool
  }
)

(define-map authorized-trainers
  { trainer: principal }
  { is-authorized: bool, specializations: (list 5 (string-ascii 50)) }
)

(define-map certification-requirements
  { certification-type: (string-ascii 50) }
  {
    required-training-hours: uint,
    minimum-exam-score: uint,
    validity-period-days: uint,
    renewal-required: bool
  }
)

;; Authorization Functions
(define-public (authorize-trainer
  (trainer principal)
  (specializations (list 5 (string-ascii 50)))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-trainers
      { trainer: trainer }
      { is-authorized: true, specializations: specializations }
    ))
  )
)

(define-private (is-authorized-trainer (trainer principal))
  (default-to false
    (get is-authorized (map-get? authorized-trainers { trainer: trainer }))
  )
)

;; Certification Requirements Setup
(define-public (set-certification-requirements
  (certification-type (string-ascii 50))
  (required-hours uint)
  (minimum-score uint)
  (validity-days uint)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= minimum-score u100) ERR-INVALID-CERTIFICATION-TYPE)
    (ok (map-set certification-requirements
      { certification-type: certification-type }
      {
        required-training-hours: required-hours,
        minimum-exam-score: minimum-score,
        validity-period-days: validity-days,
        renewal-required: true
      }
    ))
  )
)

;; Training Management
(define-public (record-training-completion
  (worker principal)
  (training-type (string-ascii 50))
  (score uint)
)
  (let
    (
      (training-id (var-get next-training-id))
      (requirements (map-get? certification-requirements { certification-type: training-type }))
      (minimum-score (default-to u70 (get minimum-exam-score requirements)))
      (passed (>= score minimum-score))
    )
    (asserts! (is-authorized-trainer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= score u100) ERR-INVALID-CERTIFICATION-TYPE)

    (map-set training-records
      { training-id: training-id }
      {
        worker: worker,
        training-type: training-type,
        completion-date: block-height,
        instructor: tx-sender,
        score: score,
        passed: passed,
        certification-eligible: passed
      }
    )

    (var-set next-training-id (+ training-id u1))
    (ok training-id)
  )
)

;; Certification Issuance
(define-public (issue-certification
  (worker principal)
  (certification-type (string-ascii 50))
  (expiration-date uint)
)
  (let
    (
      (certification-id (var-get next-certification-id))
      (worker-data (default-to
        { active-certifications: (list), total-certifications: u0, last-training-date: u0 }
        (map-get? worker-certifications { worker: worker })))
    )
    (asserts! (is-authorized-trainer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq certification-type "food-safety-basic")
                  (is-eq certification-type "food-safety-advanced")
                  (is-eq certification-type "allergen-awareness")
                  (is-eq certification-type "haccp-certified")
                  (is-eq certification-type "manager-certification")) ERR-INVALID-CERTIFICATION-TYPE)

    ;; Issue certification
    (map-set certifications
      { certification-id: certification-id }
      {
        worker: worker,
        certification-type: certification-type,
        issue-date: block-height,
        expiration-date: expiration-date,
        issuing-authority: tx-sender,
        is-active: true,
        renewal-count: u0
      }
    )

    ;; Update worker record
    (map-set worker-certifications
      { worker: worker }
      {
        active-certifications: (unwrap-panic (as-max-len?
          (append (get active-certifications worker-data) certification-id) u5)),
        total-certifications: (+ (get total-certifications worker-data) u1),
        last-training-date: block-height
      }
    )

    (var-set next-certification-id (+ certification-id u1))
    (ok certification-id)
  )
)

;; Certification Renewal
(define-public (renew-certification (certification-id uint))
  (let
    (
      (certification (unwrap! (map-get? certifications { certification-id: certification-id }) ERR-CERTIFICATION-NOT-FOUND))
      (requirements (map-get? certification-requirements { certification-type: (get certification-type certification) }))
      (validity-days (default-to u365 (get validity-period-days requirements)))
      (new-expiration (+ block-height (* validity-days u144))) ;; Approximate blocks per day
    )
    (asserts! (is-authorized-trainer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (< block-height (get expiration-date certification)) ERR-CERTIFICATION-EXPIRED)

    (ok (map-set certifications
      { certification-id: certification-id }
      (merge certification {
        expiration-date: new-expiration,
        renewal-count: (+ (get renewal-count certification) u1)
      })
    ))
  )
)

;; Certification Validation
(define-public (validate-worker-certification
  (worker principal)
  (required-certification-type (string-ascii 50))
)
  (let
    (
      (worker-data (map-get? worker-certifications { worker: worker }))
    )
    (match worker-data
      data (ok (has-valid-certification worker required-certification-type))
      (ok false)
    )
  )
)

(define-private (has-valid-certification (worker principal) (cert-type (string-ascii 50)))
  (let
    (
      (worker-data (map-get? worker-certifications { worker: worker }))
    )
    (match worker-data
      data (check-certifications-list (get active-certifications data) cert-type)
      false
    )
  )
)

(define-private (check-certifications-list (cert-list (list 5 uint)) (cert-type (string-ascii 50)))
  (fold check-single-certification cert-list false)
)

(define-private (check-single-certification (cert-id uint) (found bool))
  (if found
    true
    (match (map-get? certifications { certification-id: cert-id })
      cert (and (get is-active cert)
                (> (get expiration-date cert) block-height))
      false
    )
  )
)

;; Read-only Functions
(define-read-only (get-certification (certification-id uint))
  (map-get? certifications { certification-id: certification-id })
)

(define-read-only (get-worker-certifications (worker principal))
  (map-get? worker-certifications { worker: worker })
)

(define-read-only (get-training-record (training-id uint))
  (map-get? training-records { training-id: training-id })
)

(define-read-only (is-certification-valid (certification-id uint))
  (match (map-get? certifications { certification-id: certification-id })
    cert (and (get is-active cert) (> (get expiration-date cert) block-height))
    false
  )
)
