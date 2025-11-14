;; Practice Monitoring and Injury Prevention Contract
;; Tracks practice sessions, symptoms, and provides injury prevention recommendations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Intensity levels
(define-constant intensity-low u1)
(define-constant intensity-medium u2)
(define-constant intensity-high u3)
(define-constant intensity-extreme u4)

;; Risk thresholds (minutes per week)
(define-constant low-risk-threshold u600)      ;; 10 hours
(define-constant moderate-risk-threshold u900) ;; 15 hours
(define-constant high-risk-threshold u1200)    ;; 20 hours

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var symptom-counter uint u0)
(define-data-var routine-counter uint u0)

;; Data Maps

;; Practice Sessions: Track duration, intensity, and timing
(define-map practice-sessions
    { session-id: uint }
    {
        user: principal,
        duration-minutes: uint,
        intensity: uint,
        timestamp: uint,
        break-intervals: uint,
        notes: (string-ascii 256)
    }
)

;; User Practice Statistics: Weekly and monthly totals
(define-map user-practice-stats
    { user: principal, week: uint }
    {
        total-minutes: uint,
        session-count: uint,
        avg-intensity: uint,
        risk-level: uint
    }
)

;; Symptom Logs: Track physical issues and patterns
(define-map symptom-logs
    { symptom-id: uint }
    {
        user: principal,
        symptom-type: (string-ascii 64),
        severity: uint,
        timestamp: uint,
        related-session-id: (optional uint),
        description: (string-ascii 256)
    }
)

;; User Symptom History: Aggregate symptom tracking
(define-map user-symptom-history
    { user: principal, symptom-type: (string-ascii 64) }
    {
        occurrence-count: uint,
        last-occurrence: uint,
        avg-severity: uint,
        trend: (string-ascii 32)
    }
)

;; Exercise Routines: Warm-up and cool-down protocols
(define-map exercise-routines
    { routine-id: uint }
    {
        routine-name: (string-ascii 64),
        routine-type: (string-ascii 32),
        duration-minutes: uint,
        target-areas: (string-ascii 128),
        instructions: (string-ascii 512),
        difficulty: uint
    }
)

;; User Routine Assignments: Personalized exercise recommendations
(define-map user-routine-assignments
    { user: principal, routine-id: uint }
    {
        assigned-date: uint,
        completion-count: uint,
        last-completed: (optional uint),
        effectiveness-rating: (optional uint)
    }
)

;; Break Schedule Recommendations
(define-map user-break-schedules
    { user: principal }
    {
        recommended-session-length: uint,
        recommended-break-duration: uint,
        daily-practice-limit: uint,
        consecutive-days-limit: uint,
        last-updated: uint
    }
)

;; User Profiles: Basic health and experience info
(define-map user-profiles
    { user: principal }
    {
        experience-level: uint,
        injury-history: bool,
        registration-date: uint,
        total-sessions: uint,
        current-risk-level: uint
    }
)

;; Read-only functions

;; Get practice session details
(define-read-only (get-practice-session (session-id uint))
    (ok (map-get? practice-sessions { session-id: session-id }))
)

;; Get user practice statistics for a specific week
(define-read-only (get-user-practice-stats (user principal) (week uint))
    (ok (map-get? user-practice-stats { user: user, week: week }))
)

;; Get symptom log details
(define-read-only (get-symptom-log (symptom-id uint))
    (ok (map-get? symptom-logs { symptom-id: symptom-id }))
)

;; Get user symptom history for specific symptom type
(define-read-only (get-user-symptom-history (user principal) (symptom-type (string-ascii 64)))
    (ok (map-get? user-symptom-history { user: user, symptom-type: symptom-type }))
)

;; Get exercise routine details
(define-read-only (get-exercise-routine (routine-id uint))
    (ok (map-get? exercise-routines { routine-id: routine-id }))
)

;; Get user routine assignment
(define-read-only (get-user-routine-assignment (user principal) (routine-id uint))
    (ok (map-get? user-routine-assignments { user: user, routine-id: routine-id }))
)

;; Get user break schedule
(define-read-only (get-user-break-schedule (user principal))
    (ok (map-get? user-break-schedules { user: user }))
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (ok (map-get? user-profiles { user: user }))
)

;; Calculate risk level based on practice minutes
(define-read-only (calculate-risk-level (total-minutes uint))
    (ok (if (< total-minutes low-risk-threshold)
            u1  ;; Low risk
            (if (< total-minutes moderate-risk-threshold)
                u2  ;; Moderate risk
                (if (< total-minutes high-risk-threshold)
                    u3  ;; High risk
                    u4  ;; Extreme risk
                )
            )
        ))
)

;; Get current session counter
(define-read-only (get-session-counter)
    (ok (var-get session-counter))
)

;; Get current symptom counter
(define-read-only (get-symptom-counter)
    (ok (var-get symptom-counter))
)

;; Get current routine counter
(define-read-only (get-routine-counter)
    (ok (var-get routine-counter))
)

;; Public functions

;; Register new user profile
(define-public (register-user (experience-level uint) (injury-history bool))
    (let
        (
            (user tx-sender)
        )
        (asserts! (is-none (map-get? user-profiles { user: user })) err-already-exists)
        (asserts! (and (>= experience-level u1) (<= experience-level u5)) err-invalid-input)
        
        (map-set user-profiles
            { user: user }
            {
                experience-level: experience-level,
                injury-history: injury-history,
                registration-date: stacks-block-height,
                total-sessions: u0,
                current-risk-level: u1
            }
        )
        (ok true)
    )
)

;; Log a practice session
(define-public (log-practice-session 
    (duration-minutes uint)
    (intensity uint)
    (break-intervals uint)
    (notes (string-ascii 256))
    (week uint))
    (let
        (
            (session-id (+ (var-get session-counter) u1))
            (user tx-sender)
            (current-stats (default-to 
                { total-minutes: u0, session-count: u0, avg-intensity: u0, risk-level: u1 }
                (map-get? user-practice-stats { user: user, week: week })
            ))
            (new-total-minutes (+ (get total-minutes current-stats) duration-minutes))
            (new-session-count (+ (get session-count current-stats) u1))
            (new-avg-intensity (/ (+ (* (get avg-intensity current-stats) (get session-count current-stats)) intensity) new-session-count))
        )
        (asserts! (> duration-minutes u0) err-invalid-input)
        (asserts! (and (>= intensity intensity-low) (<= intensity intensity-extreme)) err-invalid-input)
        
        ;; Create practice session record
        (map-set practice-sessions
            { session-id: session-id }
            {
                user: user,
                duration-minutes: duration-minutes,
                intensity: intensity,
                timestamp: stacks-block-height,
                break-intervals: break-intervals,
                notes: notes
            }
        )
        
        ;; Update user practice statistics
        (map-set user-practice-stats
            { user: user, week: week }
            {
                total-minutes: new-total-minutes,
                session-count: new-session-count,
                avg-intensity: new-avg-intensity,
                risk-level: (unwrap-panic (calculate-risk-level new-total-minutes))
            }
        )
        
        ;; Update user profile
        (match (map-get? user-profiles { user: user })
            profile (map-set user-profiles
                { user: user }
                (merge profile { 
                    total-sessions: (+ (get total-sessions profile) u1),
                    current-risk-level: (unwrap-panic (calculate-risk-level new-total-minutes))
                })
            )
            false
        )
        
        (var-set session-counter session-id)
        (ok session-id)
    )
)

;; Log a symptom
(define-public (log-symptom
    (symptom-type (string-ascii 64))
    (severity uint)
    (related-session-id (optional uint))
    (description (string-ascii 256)))
    (let
        (
            (symptom-id (+ (var-get symptom-counter) u1))
            (user tx-sender)
            (current-history (default-to
                { occurrence-count: u0, last-occurrence: u0, avg-severity: u0, trend: "stable" }
                (map-get? user-symptom-history { user: user, symptom-type: symptom-type })
            ))
            (new-occurrence-count (+ (get occurrence-count current-history) u1))
            (new-avg-severity (/ (+ (* (get avg-severity current-history) (get occurrence-count current-history)) severity) new-occurrence-count))
        )
        (asserts! (and (>= severity u1) (<= severity u10)) err-invalid-input)
        
        ;; Create symptom log
        (map-set symptom-logs
            { symptom-id: symptom-id }
            {
                user: user,
                symptom-type: symptom-type,
                severity: severity,
                timestamp: stacks-block-height,
                related-session-id: related-session-id,
                description: description
            }
        )
        
        ;; Update symptom history
        (map-set user-symptom-history
            { user: user, symptom-type: symptom-type }
            {
                occurrence-count: new-occurrence-count,
                last-occurrence: stacks-block-height,
                avg-severity: new-avg-severity,
                trend: (if (> new-avg-severity (get avg-severity current-history)) "worsening" "improving")
            }
        )
        
        (var-set symptom-counter symptom-id)
        (ok symptom-id)
    )
)

;; Create exercise routine (owner only)
(define-public (create-exercise-routine
    (routine-name (string-ascii 64))
    (routine-type (string-ascii 32))
    (duration-minutes uint)
    (target-areas (string-ascii 128))
    (instructions (string-ascii 512))
    (difficulty uint))
    (let
        (
            (routine-id (+ (var-get routine-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (>= difficulty u1) (<= difficulty u5)) err-invalid-input)
        
        (map-set exercise-routines
            { routine-id: routine-id }
            {
                routine-name: routine-name,
                routine-type: routine-type,
                duration-minutes: duration-minutes,
                target-areas: target-areas,
                instructions: instructions,
                difficulty: difficulty
            }
        )
        
        (var-set routine-counter routine-id)
        (ok routine-id)
    )
)

;; Assign exercise routine to user
(define-public (assign-routine-to-user (user principal) (routine-id uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (map-get? exercise-routines { routine-id: routine-id })) err-not-found)
        
        (map-set user-routine-assignments
            { user: user, routine-id: routine-id }
            {
                assigned-date: stacks-block-height,
                completion-count: u0,
                last-completed: none,
                effectiveness-rating: none
            }
        )
        (ok true)
    )
)

;; Mark routine as completed
(define-public (complete-routine (routine-id uint))
    (let
        (
            (user tx-sender)
            (assignment (unwrap! (map-get? user-routine-assignments { user: user, routine-id: routine-id }) err-not-found))
        )
        (map-set user-routine-assignments
            { user: user, routine-id: routine-id }
            (merge assignment {
                completion-count: (+ (get completion-count assignment) u1),
                last-completed: (some stacks-block-height)
            })
        )
        (ok true)
    )
)

;; Rate routine effectiveness
(define-public (rate-routine-effectiveness (routine-id uint) (rating uint))
    (let
        (
            (user tx-sender)
            (assignment (unwrap! (map-get? user-routine-assignments { user: user, routine-id: routine-id }) err-not-found))
        )
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
        
        (map-set user-routine-assignments
            { user: user, routine-id: routine-id }
            (merge assignment { effectiveness-rating: (some rating) })
        )
        (ok true)
    )
)

;; Set break schedule for user
(define-public (set-break-schedule
    (recommended-session-length uint)
    (recommended-break-duration uint)
    (daily-practice-limit uint)
    (consecutive-days-limit uint))
    (let
        (
            (user tx-sender)
        )
        (asserts! (> recommended-session-length u0) err-invalid-input)
        (asserts! (> recommended-break-duration u0) err-invalid-input)
        (asserts! (> daily-practice-limit u0) err-invalid-input)
        
        (map-set user-break-schedules
            { user: user }
            {
                recommended-session-length: recommended-session-length,
                recommended-break-duration: recommended-break-duration,
                daily-practice-limit: daily-practice-limit,
                consecutive-days-limit: consecutive-days-limit,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

