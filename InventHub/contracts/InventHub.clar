;; InventHub
;; A decentralized technology innovation platform with prototype-based milestone releases

;; Constants
(define-constant TECH_DIRECTOR tx-sender)
(define-constant MINIMUM_BACKER_INVESTMENT u200)
(define-constant PITCH_DURATION u672) ;; ~7 days in blocks
(define-constant BACKER_THRESHOLD u550) ;; 55.0% represented as 550/1000
(define-constant MAX_INNOVATION_CAPITAL u600000000)
(define-constant MIN_INVENTION_NAME_LENGTH u8)
(define-constant MIN_PROPOSAL_LENGTH u20)

;; Error codes
(define-constant ERR_DIRECTOR_ONLY (err u400))
(define-constant ERR_INVALID_INVENTION (err u401))
(define-constant ERR_DUPLICATE_INVESTMENT (err u402))
(define-constant ERR_INSUFFICIENT_CAPITAL (err u403))
(define-constant ERR_PITCH_EXPIRED (err u404))
(define-constant ERR_PROTOTYPE_INVALID (err u405))
(define-constant ERR_INVENTION_NOT_FUNDED (err u406))
(define-constant ERR_INVALID_CAPITAL (err u407))
(define-constant ERR_INVALID_PROTOTYPE_COUNT (err u408))
(define-constant ERR_INVALID_INVENTION_NAME (err u409))
(define-constant ERR_INVALID_PROPOSAL (err u410))

;; Data Maps and Variables
(define-map TechInventions
    { invention-id: uint }
    {
        inventor: principal,
        invention-name: (string-ascii 100),
        tech-proposal: (string-ascii 500),
        capital-required: uint,
        prototype-count: uint,
        current-prototype: uint,
        pitch-initiated: uint,
        pitch-expires: uint,
        status: (string-ascii 20),
        total-support: uint,
        total-opposition: uint,
        total-backer-influence: uint
    }
)

(define-map PrototypePhases
    { invention-id: uint, prototype-id: uint }
    {
        phase-funding: uint,
        phase-objectives: (string-ascii 200),
        status: (string-ascii 20),
        development-report: (optional (string-ascii 200))
    }
)

(define-map BackerInvestments
    { invention-id: uint, backer: principal }
    {
        investment-size: uint,
        backs-invention: bool,
        total-committed: uint
    }
)

(define-map BackerRecords
    { backer: principal }
    { total-invested: uint }
)

(define-data-var invention-counter uint u0)

;; Helper function to get current block height
(define-private (get-current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-tech-director)
    (is-eq tx-sender TECH_DIRECTOR)
)

(define-private (calculate-backer-influence (investment-size uint))
    investment-size
)

(define-private (is-valid-invention-id (invention-id uint))
    (and (> invention-id u0) (<= invention-id (var-get invention-counter)))
)

(define-private (is-valid-prototype-id (prototype-id uint) (prototype-count uint))
    (< prototype-id prototype-count)
)

(define-private (is-valid-capital (amount uint))
    (and (> amount u0) (<= amount MAX_INNOVATION_CAPITAL))
)

(define-private (is-valid-invention-name (name (string-ascii 100)))
    (>= (len name) MIN_INVENTION_NAME_LENGTH)
)

(define-private (is-valid-proposal (proposal (string-ascii 500)))
    (>= (len proposal) MIN_PROPOSAL_LENGTH)
)

(define-private (validate-and-process-investment (backing-choice bool) (backer-influence uint) (invention-data (tuple (total-support uint) (total-opposition uint) (total-backer-influence uint))))
    (let (
        (safe-backing (validate-backing-choice backing-choice))
        (current-support (get total-support invention-data))
        (current-opposition (get total-opposition invention-data))
        (current-total-influence (get total-backer-influence invention-data))
    )
        {
            total-support: (if safe-backing 
                (+ current-support backer-influence)
                current-support
            ),
            total-opposition: (if safe-backing
                current-opposition
                (+ current-opposition backer-influence)
            ),
            total-backer-influence: (+ current-total-influence backer-influence)
        }
    )
)

(define-private (validate-backing-choice (backing-choice bool))
    (if backing-choice true false)
)

(define-private (safe-merge-invention-investment (invention-map {
        inventor: principal,
        invention-name: (string-ascii 100),
        tech-proposal: (string-ascii 500),
        capital-required: uint,
        prototype-count: uint,
        current-prototype: uint,
        pitch-initiated: uint,
        pitch-expires: uint,
        status: (string-ascii 20),
        total-support: uint,
        total-opposition: uint,
        total-backer-influence: uint
    }) 
    (investment-updates {
        total-support: uint,
        total-opposition: uint,
        total-backer-influence: uint
    }))
    (merge invention-map
        {
            total-support: (get total-support investment-updates),
            total-opposition: (get total-opposition investment-updates),
            total-backer-influence: (get total-backer-influence investment-updates)
        }
    )
)

;; Public functions
(define-public (propose-tech-invention (invention-name (string-ascii 100)) 
                                        (tech-proposal (string-ascii 500)) 
                                        (capital-required uint)
                                        (prototype-count uint))
    (begin
        (asserts! (is-valid-invention-name invention-name) ERR_INVALID_INVENTION_NAME)
        (asserts! (is-valid-proposal tech-proposal) ERR_INVALID_PROPOSAL)
        (asserts! (is-valid-capital capital-required) ERR_INVALID_CAPITAL)
        (asserts! (and (> prototype-count u0) (<= prototype-count u5)) ERR_INVALID_PROTOTYPE_COUNT)
        
        (let ((invention-id (+ (var-get invention-counter) u1))
              (current-height (get-current-block-height)))
            (map-set TechInventions
                { invention-id: invention-id }
                {
                    inventor: tx-sender,
                    invention-name: invention-name,
                    tech-proposal: tech-proposal,
                    capital-required: capital-required,
                    prototype-count: prototype-count,
                    current-prototype: u0,
                    pitch-initiated: current-height,
                    pitch-expires: (+ current-height PITCH_DURATION),
                    status: "PITCHING",
                    total-support: u0,
                    total-opposition: u0,
                    total-backer-influence: u0
                }
            )
            (var-set invention-counter invention-id)
            (ok invention-id)
        )
    )
)

(define-public (design-prototype-phase (invention-id uint) 
                                   (prototype-id uint)
                                   (phase-funding uint)
                                   (phase-objectives (string-ascii 200)))
    (begin
        (asserts! (>= (len phase-objectives) MIN_PROPOSAL_LENGTH) ERR_INVALID_PROPOSAL)
        (let ((invention (unwrap! (map-get? TechInventions {invention-id: invention-id}) ERR_INVALID_INVENTION)))
            (asserts! (is-valid-invention-id invention-id) ERR_INVALID_INVENTION)
            (asserts! (is-valid-capital phase-funding) ERR_INVALID_CAPITAL)
            (asserts! (is-valid-prototype-id prototype-id (get prototype-count invention)) ERR_PROTOTYPE_INVALID)
            (asserts! (is-eq (get inventor invention) tx-sender) ERR_DIRECTOR_ONLY)
            
            (map-set PrototypePhases
                { invention-id: invention-id, prototype-id: prototype-id }
                {
                    phase-funding: phase-funding,
                    phase-objectives: phase-objectives,
                    status: "DESIGNING",
                    development-report: none
                }
            )
            (ok true)
        )
    )
)

(define-public (provide-backer-investment (invention-id uint) (back-invention bool) (investment-size uint))
    (let (
        (invention (unwrap! (map-get? TechInventions {invention-id: invention-id}) ERR_INVALID_INVENTION))
        (current-block (get-current-block-height))
        (backer-influence (calculate-backer-influence investment-size))
        (safe-backing (validate-backing-choice back-invention))
    )
        (asserts! (is-valid-invention-id invention-id) ERR_INVALID_INVENTION)
        (asserts! (>= investment-size MINIMUM_BACKER_INVESTMENT) ERR_INSUFFICIENT_CAPITAL)
        (asserts! (<= current-block (get pitch-expires invention)) ERR_PITCH_EXPIRED)
        (asserts! (is-none (map-get? BackerInvestments {invention-id: invention-id, backer: tx-sender})) ERR_DUPLICATE_INVESTMENT)
        
        (try! (stx-transfer? investment-size tx-sender (as-contract tx-sender)))
        
        (map-set BackerInvestments
            {invention-id: invention-id, backer: tx-sender}
            {
                investment-size: investment-size,
                backs-invention: safe-backing,
                total-committed: investment-size
            }
        )
        
        (let (
            (updated-investment (validate-and-process-investment 
                safe-backing
                backer-influence
                {
                    total-support: (get total-support invention),
                    total-opposition: (get total-opposition invention),
                    total-backer-influence: (get total-backer-influence invention)
                }
            ))
        )
            (map-set TechInventions
                {invention-id: invention-id}
                (safe-merge-invention-investment invention updated-investment)
            )
            (ok true)
        )
    )
)

(define-public (submit-development-report 
    (invention-id uint)
    (prototype-id uint)
    (report (string-ascii 200)))
    
    (let (
        (invention (unwrap! (map-get? TechInventions {invention-id: invention-id}) ERR_INVALID_INVENTION))
        (prototype (unwrap! (map-get? PrototypePhases {invention-id: invention-id, prototype-id: prototype-id}) ERR_PROTOTYPE_INVALID))
    )
        (asserts! (is-valid-invention-id invention-id) ERR_INVALID_INVENTION)
        (asserts! (is-valid-prototype-id prototype-id (get prototype-count invention)) ERR_PROTOTYPE_INVALID)
        (asserts! (is-eq (get inventor invention) tx-sender) ERR_DIRECTOR_ONLY)
        (asserts! (is-eq prototype-id (get current-prototype invention)) ERR_PROTOTYPE_INVALID)
        
        (map-set PrototypePhases
            {invention-id: invention-id, prototype-id: prototype-id}
            (merge prototype
                {
                    status: "TESTING",
                    development-report: (some report)
                }
            )
        )
        (ok true)
    )
)

(define-public (approve-prototype-completion (invention-id uint) (prototype-id uint))
    (let (
        (invention (unwrap! (map-get? TechInventions {invention-id: invention-id}) ERR_INVALID_INVENTION))
        (prototype (unwrap! (map-get? PrototypePhases {invention-id: invention-id, prototype-id: prototype-id}) ERR_PROTOTYPE_INVALID))
    )
        (asserts! (is-valid-invention-id invention-id) ERR_INVALID_INVENTION)
        (asserts! (is-valid-prototype-id prototype-id (get prototype-count invention)) ERR_PROTOTYPE_INVALID)
        (asserts! (is-tech-director) ERR_DIRECTOR_ONLY)
        
        (try! (as-contract (stx-transfer? (get phase-funding prototype) tx-sender (get inventor invention))))
        
        (map-set PrototypePhases
            {invention-id: invention-id, prototype-id: prototype-id}
            (merge prototype {status: "LAUNCHED"})
        )
        
        (map-set TechInventions
            {invention-id: invention-id}
            (merge invention
                {
                    current-prototype: (+ prototype-id u1),
                    status: (if (>= (+ prototype-id u1) (get prototype-count invention))
                        "PATENTED"
                        "PITCHING"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-tech-invention (invention-id uint))
    (map-get? TechInventions {invention-id: invention-id})
)

(define-read-only (get-prototype-phase (invention-id uint) (prototype-id uint))
    (map-get? PrototypePhases {invention-id: invention-id, prototype-id: prototype-id})
)

(define-read-only (get-backer-investment (invention-id uint) (backer principal))
    (map-get? BackerInvestments {invention-id: invention-id, backer: backer})
)

(define-read-only (get-invention-verdict (invention-id uint))
    (let ((invention (unwrap! (map-get? TechInventions {invention-id: invention-id}) ERR_INVALID_INVENTION))
          (current-block (get-current-block-height)))
        (asserts! (is-valid-invention-id invention-id) ERR_INVALID_INVENTION)
        (if (>= current-block (get pitch-expires invention))
            (let (
                (total-influence (get total-backer-influence invention))
                (support-votes (get total-support invention))
            )
                (if (and
                    (> total-influence u0)
                    (>= (* support-votes u1000) (* total-influence BACKER_THRESHOLD))
                )
                    (ok "FUNDED")
                    (ok "REJECTED")
                )
            )
            (ok "PITCH_ACTIVE")
        )
    )
)

(define-read-only (get-invention-counter)
    (var-get invention-counter)
)

(define-read-only (get-backer-records (backer principal))
    (default-to { total-invested: u0 } (map-get? BackerRecords { backer: backer }))
)