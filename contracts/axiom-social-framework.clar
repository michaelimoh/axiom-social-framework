;; Axiom Social Framework - Foundational community identity protocol

;; ====================================
;; System Configuration Constants
;; ====================================

;; Primary administrator principal identifier
(define-constant ORCHESTRATOR-PRINCIPAL tx-sender)

;; Error response mappings for system operations
(define-constant ERR-ACCESS-FORBIDDEN (err u500))
(define-constant ERR-ENTITY-MISSING (err u501))
(define-constant ERR-DUPLICATE-RECORD (err u502))
(define-constant ERR-VALIDATION-FAILURE (err u503))
(define-constant ERR-OPERATION-RESTRICTED (err u504))

;; ====================================
;; Core Data Architecture Definitions
;; ====================================

;; Global counter for tracking registered participants
(define-data-var orchestrator-registry-count uint u0)

;; Comprehensive participant information repository
(define-map nexus-participant-registry
  { participant-id: uint }
  {
    display-handle: (string-ascii 50),
    principal-address: principal,
    registration-block: uint,
    description-text: (string-ascii 160),
    category-tags: (list 5 (string-ascii 30))
  }
)

;; Behavioral analytics and engagement tracking system
(define-map engagement-analytics-store
  { participant-id: uint }
  {
    last-interaction-block: uint,
    total-interactions: uint,
    recent-action-category: (string-ascii 50)
  }
)

;; Access control matrix for participant data visibility
(define-map access-control-matrix
  { participant-id: uint, accessor-principal: principal }
  { access-granted: bool }
)

;; ====================================
;; Validation and Utility Operations
;; ====================================

;; Confirms participant existence in registry system
(define-private (participant-exists-check (participant-id uint))
  (is-some (map-get? nexus-participant-registry { participant-id: participant-id }))
)

;; Validates individual category tag format compliance
(define-private (category-tag-format-check (tag (string-ascii 30)))
  (and
    (> (len tag) u0)
    (< (len tag) u31)
  )
)

;; Validates complete category tag collection integrity
(define-private (category-collection-validation (tags (list 5 (string-ascii 30))))
  (and
    (> (len tags) u0)
    (<= (len tags) u5)
    (is-eq (len (filter category-tag-format-check tags)) (len tags))
  )
)

;; Confirms participant ownership authorization
(define-private (ownership-verification-check (participant-id uint) (principal-addr principal))
  (match (map-get? nexus-participant-registry { participant-id: participant-id })
    participant-record (is-eq (get principal-address participant-record) principal-addr)
    false
  )
)

;; Advanced validation for comprehensive data integrity
(define-private (comprehensive-integrity-validation (participant-id uint))
  (and
    (participant-exists-check participant-id)
    (< participant-id (+ (var-get orchestrator-registry-count) u1))
  )
)

;; ====================================
;; Primary Registration Functions
;; ====================================

;; Register new participant in the nexus ecosystem
(define-public (register-nexus-participant
    (display-handle (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (category-tags (list 5 (string-ascii 30))))
  (let
    (
      (next-participant-id (+ (var-get orchestrator-registry-count) u1))
    )
    ;; Input parameter validation sequence
    (asserts! (and (> (len display-handle) u0) (< (len display-handle) u51)) ERR-VALIDATION-FAILURE)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-VALIDATION-FAILURE)
    (asserts! (category-collection-validation category-tags) ERR-VALIDATION-FAILURE)

    ;; Create participant record in primary registry
    (map-insert nexus-participant-registry
      { participant-id: next-participant-id }
      {
        display-handle: display-handle,
        principal-address: tx-sender,
        registration-block: block-height,
        description-text: description-text,
        category-tags: category-tags
      }
    )

    ;; Establish default access permissions
    (map-insert access-control-matrix
      { participant-id: next-participant-id, accessor-principal: tx-sender }
      { access-granted: true }
    )

    ;; Update global registry counter
    (var-set orchestrator-registry-count next-participant-id)
    (ok next-participant-id)
  )
)

;; Alternative participant enrollment mechanism
(define-public (enroll-ecosystem-participant 
    (display-handle (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (category-tags (list 5 (string-ascii 30))))
  (let
    (
      (assigned-id (+ (var-get orchestrator-registry-count) u1))
    )
    ;; Comprehensive input validation protocol
    (asserts! (and (> (len display-handle) u0) (< (len display-handle) u51)) ERR-VALIDATION-FAILURE)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-VALIDATION-FAILURE)
    (asserts! (category-collection-validation category-tags) ERR-VALIDATION-FAILURE)

    ;; Establish participant registry entry
    (map-insert nexus-participant-registry
      { participant-id: assigned-id }
      {
        display-handle: display-handle,
        principal-address: tx-sender,
        registration-block: block-height,
        description-text: description-text,
        category-tags: category-tags
      }
    )

    ;; Initialize access control permissions
    (map-insert access-control-matrix
      { participant-id: assigned-id, accessor-principal: tx-sender }
      { access-granted: true }
    )

    ;; Increment registry population counter
    (var-set orchestrator-registry-count assigned-id)
    (ok assigned-id)
  )
)

;; ====================================
;; Profile Management Operations
;; ====================================

;; Update participant display identifier
(define-public (modify-display-identifier (participant-id uint) (updated-handle (string-ascii 50)))
  (let
    (
      (participant-record (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING))
    )
    ;; Authorization and existence verification
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get principal-address participant-record) tx-sender) ERR-OPERATION-RESTRICTED)

    ;; Apply display handle modification
    (map-set nexus-participant-registry
      { participant-id: participant-id }
      (merge participant-record { display-handle: updated-handle })
    )
    (ok true)
  )
)

;; Comprehensive profile data update mechanism
(define-public (execute-complete-profile-update (participant-id uint) (updated-handle (string-ascii 50)) 
                                      (updated-description (string-ascii 160)) (updated-tags (list 5 (string-ascii 30))))
  (let
    (
      (participant-record (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING))
    )
    ;; Complete validation suite for update parameters
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get principal-address participant-record) tx-sender) ERR-OPERATION-RESTRICTED)
    (asserts! (> (len updated-handle) u0) ERR-VALIDATION-FAILURE)
    (asserts! (< (len updated-handle) u51) ERR-VALIDATION-FAILURE)
    (asserts! (category-collection-validation updated-tags) ERR-VALIDATION-FAILURE)

    ;; Execute comprehensive profile modification
    (map-set nexus-participant-registry
      { participant-id: participant-id }
      (merge participant-record { 
        display-handle: updated-handle, 
        description-text: updated-description, 
        category-tags: updated-tags 
      })
    )
    (ok true)
  )
)

;; Category tags modification functionality
(define-public (update-category-classification (participant-id uint) (revised-tags (list 5 (string-ascii 30))))
  (let
    (
      (participant-record (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING))
    )
    ;; Security and data validation checks
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get principal-address participant-record) tx-sender) ERR-OPERATION-RESTRICTED)
    (asserts! (category-collection-validation revised-tags) ERR-VALIDATION-FAILURE)

    ;; Apply category tags modification
    (map-set nexus-participant-registry
      { participant-id: participant-id }
      (merge participant-record { category-tags: revised-tags })
    )
    (ok true)
  )
)

;; ====================================
;; Analytics and Engagement Tracking
;; ====================================

;; Document participant interaction event
(define-public (log-participant-interaction (participant-id uint))
  (let
    (
      (current-analytics (default-to 
        { last-interaction-block: u0, total-interactions: u0, recent-action-category: "None" }
        (map-get? engagement-analytics-store { participant-id: participant-id })))
    )
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (map-set engagement-analytics-store
      { participant-id: participant-id }
      {
        last-interaction-block: block-height,
        total-interactions: (+ (get total-interactions current-analytics) u1),
        recent-action-category: "interaction"
      }
    )
    (ok true)
  )
)

;; Comprehensive activity logging with categorization
(define-public (record-categorized-activity (participant-id uint) (action-type (string-ascii 30)))
  (let
    (
      (existing-analytics (default-to 
        { last-interaction-block: u0, total-interactions: u0, recent-action-category: "None" }
        (map-get? engagement-analytics-store { participant-id: participant-id })))
    )
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (asserts! (> (len action-type) u0) ERR-VALIDATION-FAILURE)

    ;; Store enhanced activity metrics
    (map-set engagement-analytics-store
      { participant-id: participant-id }
      {
        last-interaction-block: block-height,
        total-interactions: (+ (get total-interactions existing-analytics) u1),
        recent-action-category: action-type
      }
    )
    (ok true)
  )
)

;; ====================================
;; Authentication and Authorization
;; ====================================

;; Verify participant ownership credentials
(define-public (authenticate-participant-ownership (participant-id uint) (verification-principal principal))
  (let
    (
      (participant-record (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING))
    )
    (ok (is-eq verification-principal (get principal-address participant-record)))
  )
)

;; Access control verification for profile data
(define-public (validate-profile-access (participant-id uint) (requesting-principal principal))
  (let
    (
      (participant-record (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING))
    )
    ;; Confirm principal has legitimate access to profile
    (asserts! (is-eq (get principal-address participant-record) requesting-principal) ERR-OPERATION-RESTRICTED)
    (ok true)
  )
)

;; ====================================
;; Advanced Utility Functions
;; ====================================

;; Streamlined category tags update mechanism
(define-public (quick-tags-modification (participant-id uint) (replacement-tags (list 5 (string-ascii 30))))
  (begin
    (asserts! (participant-exists-check participant-id) ERR-ENTITY-MISSING)
    (asserts! (category-collection-validation replacement-tags) ERR-VALIDATION-FAILURE)
    (map-set nexus-participant-registry
      { participant-id: participant-id }
      (merge (unwrap! (map-get? nexus-participant-registry { participant-id: participant-id }) ERR-ENTITY-MISSING) 
             { category-tags: replacement-tags })
    )
    (ok "Category tags modification completed successfully")
  )
)

;; Enhanced participant registry creation operation
(define-public (establish-digital-identity
    (handle-identifier (string-ascii 50)) 
    (profile-description (string-ascii 160)) 
    (classification-markers (list 5 (string-ascii 30))))
  (let
    (
      (registry-index (+ (var-get orchestrator-registry-count) u1))
    )
    ;; Rigorous validation protocol for all inputs
    (asserts! (and (> (len handle-identifier) u0) (< (len handle-identifier) u51)) ERR-VALIDATION-FAILURE)
    (asserts! (and (> (len profile-description) u0) (< (len profile-description) u161)) ERR-VALIDATION-FAILURE)
    (asserts! (category-collection-validation classification-markers) ERR-VALIDATION-FAILURE)

    ;; Establish comprehensive participant record
    (map-insert nexus-participant-registry
      { participant-id: registry-index }
      {
        display-handle: handle-identifier,
        principal-address: tx-sender,
        registration-block: block-height,
        description-text: profile-description,
        category-tags: classification-markers
      }
    )

    ;; Configure initial access permissions
    (map-insert access-control-matrix
      { participant-id: registry-index, accessor-principal: tx-sender }
      { access-granted: true }
    )

    ;; Update orchestrator registry metrics
    (var-set orchestrator-registry-count registry-index)
    (ok registry-index)
  )
)

