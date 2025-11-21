;; title: ClinicFlow
;; version: 1.0.0
;; summary: Telehealth protocol tokenizing remote healthcare adoption
;; description: A decentralized protocol for tokenizing remote healthcare adoption,
;;              digital health platforms, and virtual care infrastructure through
;;              synthetic derivatives and incentive mechanisms.

;; traits
;; SIP-010 Trait Definition
(define-trait sip-010-trait
    (
        (transfer (uint principal principal (optional (buff 34))) (response bool uint))
        (get-name () (response (string-ascii 32) uint))
        (get-symbol () (response (string-ascii 32) uint))
        (get-decimals () (response uint uint))
        (get-balance (principal) (response uint uint))
        (get-total-supply () (response uint uint))
        (get-token-uri () (response (optional (string-utf8 256)) uint))
    )
)

;; token definitions
(define-fungible-token clinic-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-provider (err u102))
(define-constant err-invalid-session (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-already-registered (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-session-not-completed (err u107))
(define-constant err-already-rated (err u108))
(define-constant err-invalid-derivative (err u109))

;; Token parameters
(define-constant token-name "ClinicFlow Token")
(define-constant token-symbol "CLINIC")
(define-constant token-decimals u6)
(define-constant token-uri (some u"https://clinicflow.protocol/token-metadata.json"))

;; Reward and staking parameters
(define-constant session-reward u1000000) ;; 1 CLINIC per session
(define-constant provider-stake-required u10000000) ;; 10 CLINIC stake required
(define-constant derivative-creation-fee u5000000) ;; 5 CLINIC fee

;; data vars
(define-data-var total-providers uint u0)
(define-data-var total-sessions uint u0)
(define-data-var total-derivatives uint u0)
(define-data-var protocol-enabled bool true)

;; data maps

;; Provider registry
(define-map providers
    principal
    {
        registered-at: uint,
        total-sessions: uint,
        rating: uint,
        rating-count: uint,
        staked-amount: uint,
        specialization: (string-ascii 50),
        active: bool
    }
)

;; Virtual care sessions
(define-map sessions
    uint
    {
        provider: principal,
        patient: principal,
        session-type: (string-ascii 30),
        timestamp: uint,
        duration: uint,
        completed: bool,
        rated: bool
    }
)

;; Synthetic derivatives tracking healthcare metrics
(define-map derivatives
    uint
    {
        name: (string-ascii 50),
        metric-type: (string-ascii 30),
        creator: principal,
        created-at: uint,
        total-value-locked: uint,
        performance-index: uint,
        active: bool
    }
)

;; User positions in derivatives
(define-map derivative-positions
    {derivative-id: uint, user: principal}
    {
        amount: uint,
        entry-index: uint,
        timestamp: uint
    }
)

;; Session ratings
(define-map session-ratings
    uint
    {
        rating: uint,
        feedback: (string-ascii 200)
    }
)

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? clinic-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok token-name)
)

(define-read-only (get-symbol)
    (ok token-symbol)
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance clinic-token who))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply clinic-token))
)

(define-read-only (get-token-uri)
    (ok token-uri)
)

;; Public Functions - Provider Management

(define-public (register-provider (specialization (string-ascii 50)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (var-get protocol-enabled) err-not-authorized)
        (asserts! (is-none (map-get? providers caller)) err-already-registered)
        (asserts! (>= (ft-get-balance clinic-token caller) provider-stake-required) err-insufficient-balance)

        ;; Stake tokens
        (try! (ft-transfer? clinic-token provider-stake-required caller (as-contract tx-sender)))

        ;; Register provider
        (map-set providers caller {
            registered-at: stacks-block-height,
            total-sessions: u0,
            rating: u0,
            rating-count: u0,
            staked-amount: provider-stake-required,
            specialization: specialization,
            active: true
        })

        (var-set total-providers (+ (var-get total-providers) u1))
        (ok true)
    )
)

(define-public (deactivate-provider)
    (let
        (
            (caller tx-sender)
            (provider-data (unwrap! (map-get? providers caller) err-invalid-provider))
        )
        (asserts! (get active provider-data) err-invalid-provider)

        ;; Return staked tokens
        (try! (as-contract (ft-transfer? clinic-token (get staked-amount provider-data) tx-sender caller)))

        ;; Deactivate provider
        (map-set providers caller (merge provider-data {active: false, staked-amount: u0}))
        (ok true)
    )
)

;; Public Functions - Session Management

(define-public (create-session (provider principal) (session-type (string-ascii 30)) (duration uint))
    (let
        (
            (session-id (var-get total-sessions))
            (caller tx-sender)
            (provider-data (unwrap! (map-get? providers provider) err-invalid-provider))
        )
        (asserts! (var-get protocol-enabled) err-not-authorized)
        (asserts! (get active provider-data) err-invalid-provider)
        (asserts! (> duration u0) err-invalid-amount)

        ;; Create session
        (map-set sessions session-id {
            provider: provider,
            patient: caller,
            session-type: session-type,
            timestamp: stacks-block-height,
            duration: duration,
            completed: false,
            rated: false
        })

        (var-set total-sessions (+ session-id u1))
        (ok session-id)
    )
)

(define-public (complete-session (session-id uint))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-invalid-session))
            (provider (get provider session-data))
            (patient (get patient session-data))
            (provider-data (unwrap! (map-get? providers provider) err-invalid-provider))
        )
        (asserts! (or (is-eq tx-sender provider) (is-eq tx-sender patient)) err-not-authorized)
        (asserts! (not (get completed session-data)) err-invalid-session)

        ;; Mark session as completed
        (map-set sessions session-id (merge session-data {completed: true}))

        ;; Reward provider with tokens
        (try! (ft-mint? clinic-token session-reward provider))

        ;; Update provider stats
        (map-set providers provider (merge provider-data {
            total-sessions: (+ (get total-sessions provider-data) u1)
        }))

        (ok true)
    )
)

(define-public (rate-session (session-id uint) (rating uint) (feedback (string-ascii 200)))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-invalid-session))
            (provider (get provider session-data))
            (patient (get patient session-data))
            (provider-data (unwrap! (map-get? providers provider) err-invalid-provider))
        )
        (asserts! (is-eq tx-sender patient) err-not-authorized)
        (asserts! (get completed session-data) err-session-not-completed)
        (asserts! (not (get rated session-data)) err-already-rated)
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-amount)

        ;; Store rating
        (map-set session-ratings session-id {
            rating: rating,
            feedback: feedback
        })

        ;; Update session
        (map-set sessions session-id (merge session-data {rated: true}))

        ;; Update provider rating
        (let
            (
                (current-rating (get rating provider-data))
                (rating-count (get rating-count provider-data))
                (new-rating-count (+ rating-count u1))
                (new-rating (/ (+ (* current-rating rating-count) (* rating u100)) new-rating-count))
            )
            (map-set providers provider (merge provider-data {
                rating: new-rating,
                rating-count: new-rating-count
            }))
        )

        (ok true)
    )
)

;; Public Functions - Synthetic Derivatives

(define-public (create-derivative (name (string-ascii 50)) (metric-type (string-ascii 30)))
    (let
        (
            (derivative-id (var-get total-derivatives))
            (caller tx-sender)
        )
        (asserts! (var-get protocol-enabled) err-not-authorized)
        (asserts! (>= (ft-get-balance clinic-token caller) derivative-creation-fee) err-insufficient-balance)

        ;; Charge creation fee
        (try! (ft-transfer? clinic-token derivative-creation-fee caller (as-contract tx-sender)))

        ;; Create derivative
        (map-set derivatives derivative-id {
            name: name,
            metric-type: metric-type,
            creator: caller,
            created-at: stacks-block-height,
            total-value-locked: u0,
            performance-index: u100,
            active: true
        })

        (var-set total-derivatives (+ derivative-id u1))
        (ok derivative-id)
    )
)

(define-public (stake-in-derivative (derivative-id uint) (amount uint))
    (let
        (
            (caller tx-sender)
            (derivative-data (unwrap! (map-get? derivatives derivative-id) err-invalid-derivative))
            (current-position (default-to {amount: u0, entry-index: u0, timestamp: u0}
                (map-get? derivative-positions {derivative-id: derivative-id, user: caller})))
        )
        (asserts! (get active derivative-data) err-invalid-derivative)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= (ft-get-balance clinic-token caller) amount) err-insufficient-balance)

        ;; Transfer tokens to contract
        (try! (ft-transfer? clinic-token amount caller (as-contract tx-sender)))

        ;; Update position
        (map-set derivative-positions {derivative-id: derivative-id, user: caller} {
            amount: (+ (get amount current-position) amount),
            entry-index: (get performance-index derivative-data),
            timestamp: stacks-block-height
        })

        ;; Update derivative TVL
        (map-set derivatives derivative-id (merge derivative-data {
            total-value-locked: (+ (get total-value-locked derivative-data) amount)
        }))

        (ok true)
    )
)

(define-public (unstake-from-derivative (derivative-id uint) (amount uint))
    (let
        (
            (caller tx-sender)
            (derivative-data (unwrap! (map-get? derivatives derivative-id) err-invalid-derivative))
            (position (unwrap! (map-get? derivative-positions {derivative-id: derivative-id, user: caller})
                err-insufficient-balance))
        )
        (asserts! (>= (get amount position) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Transfer tokens back to user
        (try! (as-contract (ft-transfer? clinic-token amount tx-sender caller)))

        ;; Update position
        (if (is-eq (get amount position) amount)
            (map-delete derivative-positions {derivative-id: derivative-id, user: caller})
            (map-set derivative-positions {derivative-id: derivative-id, user: caller}
                (merge position {amount: (- (get amount position) amount)}))
        )

        ;; Update derivative TVL
        (map-set derivatives derivative-id (merge derivative-data {
            total-value-locked: (- (get total-value-locked derivative-data) amount)
        }))

        (ok true)
    )
)

;; Admin Functions

(define-public (toggle-protocol)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-enabled (not (var-get protocol-enabled)))
        (ok (var-get protocol-enabled))
    )
)

(define-public (mint-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? clinic-token amount recipient))
        (ok true)
    )
)

(define-public (update-derivative-index (derivative-id uint) (new-index uint))
    (let
        (
            (derivative-data (unwrap! (map-get? derivatives derivative-id) err-invalid-derivative))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set derivatives derivative-id (merge derivative-data {performance-index: new-index}))
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-provider (provider principal))
    (ok (map-get? providers provider))
)

(define-read-only (get-session (session-id uint))
    (ok (map-get? sessions session-id))
)

(define-read-only (get-derivative (derivative-id uint))
    (ok (map-get? derivatives derivative-id))
)

(define-read-only (get-derivative-position (derivative-id uint) (user principal))
    (ok (map-get? derivative-positions {derivative-id: derivative-id, user: user}))
)

(define-read-only (get-session-rating (session-id uint))
    (ok (map-get? session-ratings session-id))
)

(define-read-only (get-protocol-stats)
    (ok {
        total-providers: (var-get total-providers),
        total-sessions: (var-get total-sessions),
        total-derivatives: (var-get total-derivatives),
        protocol-enabled: (var-get protocol-enabled),
        total-supply: (ft-get-supply clinic-token)
    })
)

(define-read-only (is-protocol-enabled)
    (ok (var-get protocol-enabled))
)

;; Initialize
(begin
    (try! (ft-mint? clinic-token u100000000000 contract-owner))
)
