;; Breathing and Wellness Analysis Contract
;; Monitors breathing patterns, wellness factors, and provides holistic health support

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-unauthorized (err u204))

;; Breathing efficiency levels
(define-constant breathing-excellent u5)
(define-constant breathing-good u4)
(define-constant breathing-adequate u3)
(define-constant breathing-poor u2)
(define-constant breathing-critical u1)

;; Wellness score thresholds
(define-constant wellness-optimal u80)
(define-constant wellness-good u60)
(define-constant wellness-moderate u40)
(define-constant wellness-poor u20)

;; Data Variables
(define-data-var breathing-session-counter uint u0)
(define-data-var wellness-log-counter uint u0)
(define-data-var exercise-protocol-counter uint u0)
(define-data-var provider-counter uint u0)

;; Data Maps

;; Breathing Sessions: Track breathing patterns and efficiency
(define-map breathing-sessions
    { session-id: uint }
    {
        user: principal,
        duration-minutes: uint,
        breathing-rate: uint,
        efficiency-score: uint,
        pattern-type: (string-ascii 64),
        notes: (string-ascii 256),
        timestamp: uint
    }
)

;; User Breathing Statistics: Aggregate breathing data
(define-map user-breathing-stats
    { user: principal }
    {
        total-sessions: uint,
        avg-efficiency: uint,
        avg-breathing-rate: uint,
        last-session: uint,
        trend: (string-ascii 32)
    }
)

;; Wellness Logs: Track daily wellness factors
(define-map wellness-logs
    { log-id: uint }
    {
        user: principal,
        date: uint,
        sleep-hours: uint,
        stress-level: uint,
        hydration-level: uint,
        energy-level: uint,
        overall-score: uint,
        notes: (string-ascii 256)
    }
)

;; User Wellness Trends: Weekly and monthly wellness averages
(define-map user-wellness-trends
    { user: principal, period: uint }
    {
        avg-sleep: uint,
        avg-stress: uint,
        avg-hydration: uint,
        avg-energy: uint,
        avg-overall: uint,
        trend-direction: (string-ascii 32)
    }
)

;; Breathing Exercise Protocols: Techniques and instructions
(define-map breathing-exercise-protocols
    { protocol-id: uint }
    {
        protocol-name: (string-ascii 64),
        protocol-type: (string-ascii 32),
        duration-minutes: uint,
        target-condition: (string-ascii 128),
        instructions: (string-ascii 512),
        difficulty: uint,
        benefits: (string-ascii 256)
    }
)

;; User Protocol Assignments: Personalized breathing exercises
(define-map user-protocol-assignments
    { user: principal, protocol-id: uint }
    {
        assigned-date: uint,
        completion-count: uint,
        last-completed: (optional uint),
        effectiveness-rating: (optional uint),
        notes: (string-ascii 256)
    }
)

;; Mindfulness Sessions: Meditation and relaxation tracking
(define-map mindfulness-sessions
    { user: principal, session-date: uint }
    {
        session-type: (string-ascii 64),
        duration-minutes: uint,
        anxiety-before: uint,
        anxiety-after: uint,
        effectiveness: uint,
        notes: (string-ascii 256)
    }
)

;; Medical Providers: Healthcare professionals network
(define-map medical-providers
    { provider-id: uint }
    {
        provider-name: (string-ascii 128),
        specialty: (string-ascii 64),
        contact-info: (string-ascii 256),
        musician-experience: bool,
        rating: uint,
        verified: bool
    }
)

;; User Provider Connections: Track patient-provider relationships
(define-map user-provider-connections
    { user: principal, provider-id: uint }
    {
        connection-date: uint,
        last-consultation: (optional uint),
        total-consultations: uint,
        user-rating: (optional uint),
        notes: (string-ascii 256)
    }
)

;; User Wellness Profiles: Comprehensive health overview
(define-map user-wellness-profiles
    { user: principal }
    {
        registration-date: uint,
        primary-concerns: (string-ascii 256),
        current-wellness-score: uint,
        breathing-efficiency: uint,
        anxiety-level: uint,
        last-updated: uint
    }
)

;; Read-only functions

;; Get breathing session details
(define-read-only (get-breathing-session (session-id uint))
    (ok (map-get? breathing-sessions { session-id: session-id }))
)

;; Get user breathing statistics
(define-read-only (get-user-breathing-stats (user principal))
    (ok (map-get? user-breathing-stats { user: user }))
)

;; Get wellness log details
(define-read-only (get-wellness-log (log-id uint))
    (ok (map-get? wellness-logs { log-id: log-id }))
)

;; Get user wellness trends for specific period
(define-read-only (get-user-wellness-trends (user principal) (period uint))
    (ok (map-get? user-wellness-trends { user: user, period: period }))
)

;; Get breathing exercise protocol details
(define-read-only (get-breathing-protocol (protocol-id uint))
    (ok (map-get? breathing-exercise-protocols { protocol-id: protocol-id }))
)

;; Get user protocol assignment
(define-read-only (get-user-protocol-assignment (user principal) (protocol-id uint))
    (ok (map-get? user-protocol-assignments { user: user, protocol-id: protocol-id }))
)

;; Get mindfulness session
(define-read-only (get-mindfulness-session (user principal) (session-date uint))
    (ok (map-get? mindfulness-sessions { user: user, session-date: session-date }))
)

;; Get medical provider details
(define-read-only (get-medical-provider (provider-id uint))
    (ok (map-get? medical-providers { provider-id: provider-id }))
)

;; Get user provider connection
(define-read-only (get-user-provider-connection (user principal) (provider-id uint))
    (ok (map-get? user-provider-connections { user: user, provider-id: provider-id }))
)

;; Get user wellness profile
(define-read-only (get-user-wellness-profile (user principal))
    (ok (map-get? user-wellness-profiles { user: user }))
)

;; Calculate overall wellness score from individual factors
(define-read-only (calculate-wellness-score (sleep uint) (stress uint) (hydration uint) (energy uint))
    (let
        (
            (sleep-score (/ (* sleep u100) u10))  ;; Normalize sleep hours (0-10) to 0-100
            (stress-score (- u100 (* stress u10))) ;; Inverse stress (1-10 becomes 90-0)
            (hydration-score (* hydration u10))    ;; Hydration level (1-10) to 0-100
            (energy-score (* energy u10))          ;; Energy level (1-10) to 0-100
            (total (/ (+ sleep-score stress-score hydration-score energy-score) u4))
        )
        (ok total)
    )
)

;; Assess breathing efficiency based on rate and pattern
(define-read-only (assess-breathing-efficiency (breathing-rate uint) (efficiency-score uint))
    (ok (if (and (>= efficiency-score u80) (>= breathing-rate u12) (<= breathing-rate u20))
            breathing-excellent
            (if (and (>= efficiency-score u60) (>= breathing-rate u10) (<= breathing-rate u25))
                breathing-good
                (if (>= efficiency-score u40)
                    breathing-adequate
                    (if (>= efficiency-score u20)
                        breathing-poor
                        breathing-critical
                    )
                )
            )
        ))
)

;; Get current counters
(define-read-only (get-breathing-session-counter)
    (ok (var-get breathing-session-counter))
)

(define-read-only (get-wellness-log-counter)
    (ok (var-get wellness-log-counter))
)

(define-read-only (get-exercise-protocol-counter)
    (ok (var-get exercise-protocol-counter))
)

(define-read-only (get-provider-counter)
    (ok (var-get provider-counter))
)

;; Public functions

;; Register wellness profile
(define-public (register-wellness-profile (primary-concerns (string-ascii 256)))
    (let
        (
            (user tx-sender)
        )
        (asserts! (is-none (map-get? user-wellness-profiles { user: user })) err-already-exists)
        
        (map-set user-wellness-profiles
            { user: user }
            {
                registration-date: stacks-block-height,
                primary-concerns: primary-concerns,
                current-wellness-score: u50,
                breathing-efficiency: u3,
                anxiety-level: u5,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Log breathing session
(define-public (log-breathing-session
    (duration-minutes uint)
    (breathing-rate uint)
    (efficiency-score uint)
    (pattern-type (string-ascii 64))
    (notes (string-ascii 256)))
    (let
        (
            (session-id (+ (var-get breathing-session-counter) u1))
            (user tx-sender)
            (current-stats (default-to
                { total-sessions: u0, avg-efficiency: u0, avg-breathing-rate: u0, last-session: u0, trend: "stable" }
                (map-get? user-breathing-stats { user: user })
            ))
            (new-session-count (+ (get total-sessions current-stats) u1))
            (new-avg-efficiency (/ (+ (* (get avg-efficiency current-stats) (get total-sessions current-stats)) efficiency-score) new-session-count))
            (new-avg-rate (/ (+ (* (get avg-breathing-rate current-stats) (get total-sessions current-stats)) breathing-rate) new-session-count))
        )
        (asserts! (> duration-minutes u0) err-invalid-input)
        (asserts! (and (>= breathing-rate u1) (<= breathing-rate u60)) err-invalid-input)
        (asserts! (and (>= efficiency-score u0) (<= efficiency-score u100)) err-invalid-input)
        
        ;; Create breathing session record
        (map-set breathing-sessions
            { session-id: session-id }
            {
                user: user,
                duration-minutes: duration-minutes,
                breathing-rate: breathing-rate,
                efficiency-score: efficiency-score,
                pattern-type: pattern-type,
                notes: notes,
                timestamp: stacks-block-height
            }
        )
        
        ;; Update user breathing statistics
        (map-set user-breathing-stats
            { user: user }
            {
                total-sessions: new-session-count,
                avg-efficiency: new-avg-efficiency,
                avg-breathing-rate: new-avg-rate,
                last-session: stacks-block-height,
                trend: (if (> new-avg-efficiency (get avg-efficiency current-stats)) "improving" "declining")
            }
        )
        
        ;; Update wellness profile
        (match (map-get? user-wellness-profiles { user: user })
            profile (map-set user-wellness-profiles
                { user: user }
                (merge profile {
                    breathing-efficiency: (unwrap-panic (assess-breathing-efficiency breathing-rate efficiency-score)),
                    last-updated: stacks-block-height
                })
            )
            false
        )
        
        (var-set breathing-session-counter session-id)
        (ok session-id)
    )
)

;; Log daily wellness
(define-public (log-wellness
    (sleep-hours uint)
    (stress-level uint)
    (hydration-level uint)
    (energy-level uint)
    (notes (string-ascii 256))
    (period uint))
    (let
        (
            (log-id (+ (var-get wellness-log-counter) u1))
            (user tx-sender)
            (overall-score (unwrap-panic (calculate-wellness-score sleep-hours stress-level hydration-level energy-level)))
            (current-trends (default-to
                { avg-sleep: u0, avg-stress: u0, avg-hydration: u0, avg-energy: u0, avg-overall: u0, trend-direction: "stable" }
                (map-get? user-wellness-trends { user: user, period: period })
            ))
        )
        (asserts! (and (>= sleep-hours u0) (<= sleep-hours u12)) err-invalid-input)
        (asserts! (and (>= stress-level u1) (<= stress-level u10)) err-invalid-input)
        (asserts! (and (>= hydration-level u1) (<= hydration-level u10)) err-invalid-input)
        (asserts! (and (>= energy-level u1) (<= energy-level u10)) err-invalid-input)
        
        ;; Create wellness log
        (map-set wellness-logs
            { log-id: log-id }
            {
                user: user,
                date: stacks-block-height,
                sleep-hours: sleep-hours,
                stress-level: stress-level,
                hydration-level: hydration-level,
                energy-level: energy-level,
                overall-score: overall-score,
                notes: notes
            }
        )
        
        ;; Update wellness trends (simplified averaging)
        (map-set user-wellness-trends
            { user: user, period: period }
            {
                avg-sleep: (/ (+ (get avg-sleep current-trends) sleep-hours) u2),
                avg-stress: (/ (+ (get avg-stress current-trends) stress-level) u2),
                avg-hydration: (/ (+ (get avg-hydration current-trends) hydration-level) u2),
                avg-energy: (/ (+ (get avg-energy current-trends) energy-level) u2),
                avg-overall: (/ (+ (get avg-overall current-trends) overall-score) u2),
                trend-direction: (if (> overall-score (get avg-overall current-trends)) "improving" "declining")
            }
        )
        
        ;; Update wellness profile
        (match (map-get? user-wellness-profiles { user: user })
            profile (map-set user-wellness-profiles
                { user: user }
                (merge profile {
                    current-wellness-score: overall-score,
                    last-updated: stacks-block-height
                })
            )
            false
        )
        
        (var-set wellness-log-counter log-id)
        (ok log-id)
    )
)

;; Create breathing exercise protocol (owner only)
(define-public (create-breathing-protocol
    (protocol-name (string-ascii 64))
    (protocol-type (string-ascii 32))
    (duration-minutes uint)
    (target-condition (string-ascii 128))
    (instructions (string-ascii 512))
    (difficulty uint)
    (benefits (string-ascii 256)))
    (let
        (
            (protocol-id (+ (var-get exercise-protocol-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (>= difficulty u1) (<= difficulty u5)) err-invalid-input)
        
        (map-set breathing-exercise-protocols
            { protocol-id: protocol-id }
            {
                protocol-name: protocol-name,
                protocol-type: protocol-type,
                duration-minutes: duration-minutes,
                target-condition: target-condition,
                instructions: instructions,
                difficulty: difficulty,
                benefits: benefits
            }
        )
        
        (var-set exercise-protocol-counter protocol-id)
        (ok protocol-id)
    )
)

;; Assign breathing protocol to user
(define-public (assign-protocol-to-user (user principal) (protocol-id uint) (notes (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (map-get? breathing-exercise-protocols { protocol-id: protocol-id })) err-not-found)
        
        (map-set user-protocol-assignments
            { user: user, protocol-id: protocol-id }
            {
                assigned-date: stacks-block-height,
                completion-count: u0,
                last-completed: none,
                effectiveness-rating: none,
                notes: notes
            }
        )
        (ok true)
    )
)

;; Complete breathing protocol
(define-public (complete-breathing-protocol (protocol-id uint))
    (let
        (
            (user tx-sender)
            (assignment (unwrap! (map-get? user-protocol-assignments { user: user, protocol-id: protocol-id }) err-not-found))
        )
        (map-set user-protocol-assignments
            { user: user, protocol-id: protocol-id }
            (merge assignment {
                completion-count: (+ (get completion-count assignment) u1),
                last-completed: (some stacks-block-height)
            })
        )
        (ok true)
    )
)

;; Rate protocol effectiveness
(define-public (rate-protocol-effectiveness (protocol-id uint) (rating uint))
    (let
        (
            (user tx-sender)
            (assignment (unwrap! (map-get? user-protocol-assignments { user: user, protocol-id: protocol-id }) err-not-found))
        )
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
        
        (map-set user-protocol-assignments
            { user: user, protocol-id: protocol-id }
            (merge assignment { effectiveness-rating: (some rating) })
        )
        (ok true)
    )
)

;; Log mindfulness session
(define-public (log-mindfulness-session
    (session-type (string-ascii 64))
    (duration-minutes uint)
    (anxiety-before uint)
    (anxiety-after uint)
    (notes (string-ascii 256)))
    (let
        (
            (user tx-sender)
            (effectiveness (if (>= anxiety-before anxiety-after)
                (- anxiety-before anxiety-after)
                u0
            ))
        )
        (asserts! (and (>= anxiety-before u1) (<= anxiety-before u10)) err-invalid-input)
        (asserts! (and (>= anxiety-after u1) (<= anxiety-after u10)) err-invalid-input)
        (asserts! (> duration-minutes u0) err-invalid-input)
        
        (map-set mindfulness-sessions
            { user: user, session-date: stacks-block-height }
            {
                session-type: session-type,
                duration-minutes: duration-minutes,
                anxiety-before: anxiety-before,
                anxiety-after: anxiety-after,
                effectiveness: effectiveness,
                notes: notes
            }
        )
        
        ;; Update wellness profile anxiety level
        (match (map-get? user-wellness-profiles { user: user })
            profile (map-set user-wellness-profiles
                { user: user }
                (merge profile {
                    anxiety-level: anxiety-after,
                    last-updated: stacks-block-height
                })
            )
            false
        )
        
        (ok true)
    )
)

;; Register medical provider (owner only)
(define-public (register-medical-provider
    (provider-name (string-ascii 128))
    (specialty (string-ascii 64))
    (contact-info (string-ascii 256))
    (musician-experience bool))
    (let
        (
            (provider-id (+ (var-get provider-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set medical-providers
            { provider-id: provider-id }
            {
                provider-name: provider-name,
                specialty: specialty,
                contact-info: contact-info,
                musician-experience: musician-experience,
                rating: u0,
                verified: true
            }
        )
        
        (var-set provider-counter provider-id)
        (ok provider-id)
    )
)

;; Connect with medical provider
(define-public (connect-with-provider (provider-id uint) (notes (string-ascii 256)))
    (let
        (
            (user tx-sender)
        )
        (asserts! (is-some (map-get? medical-providers { provider-id: provider-id })) err-not-found)
        
        (map-set user-provider-connections
            { user: user, provider-id: provider-id }
            {
                connection-date: stacks-block-height,
                last-consultation: none,
                total-consultations: u0,
                user-rating: none,
                notes: notes
            }
        )
        (ok true)
    )
)

;; Log consultation with provider
(define-public (log-consultation (provider-id uint))
    (let
        (
            (user tx-sender)
            (connection (unwrap! (map-get? user-provider-connections { user: user, provider-id: provider-id }) err-not-found))
        )
        (map-set user-provider-connections
            { user: user, provider-id: provider-id }
            (merge connection {
                last-consultation: (some stacks-block-height),
                total-consultations: (+ (get total-consultations connection) u1)
            })
        )
        (ok true)
    )
)

;; Rate medical provider
(define-public (rate-provider (provider-id uint) (rating uint))
    (let
        (
            (user tx-sender)
            (connection (unwrap! (map-get? user-provider-connections { user: user, provider-id: provider-id }) err-not-found))
        )
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
        
        (map-set user-provider-connections
            { user: user, provider-id: provider-id }
            (merge connection { user-rating: (some rating) })
        )
        (ok true)
    )
)

