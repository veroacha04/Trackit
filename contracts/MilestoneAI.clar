;; MilestoneAI - Developmental Milestone Prediction and Activity Recommendations
;; Contract for tracking developmental milestones and recommending age-appropriate activities

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-MILESTONE u402)
(define-constant ERR-INVALID-AGE u403)
(define-constant ERR-MILESTONE-EXISTS u404)
(define-constant ERR-NOT-FOUND u405)

;; Data structures
(define-map milestones
  { milestone-id: uint }
  {
    name: (string-ascii 50),
    age-months-min: uint,
    age-months-max: uint,
    description: (string-ascii 200)
  }
)

(define-map activities
  { activity-id: uint }
  {
    milestone-id: uint,
    activity-name: (string-ascii 50),
    description: (string-ascii 200),
    difficulty: (string-ascii 10)
  }
)

(define-map child-progress
  { child-id: uint, milestone-id: uint }
  {
    achieved: bool,
    date-achieved: uint,
    notes: (string-ascii 200)
  }
)

(define-data-var milestone-counter uint u0)
(define-data-var activity-counter uint u0)
(define-data-var child-counter uint u0)

;; Admin function to add a milestone
(define-public (add-milestone (name (string-ascii 50)) (min-age uint) (max-age uint) (description (string-ascii 200)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-UNAUTHORIZED))
    (asserts! (< min-age max-age) (err ERR-INVALID-AGE))
    (let ((milestone-id (var-get milestone-counter)))
      (map-insert milestones
        { milestone-id: milestone-id }
        {
          name: name,
          age-months-min: min-age,
          age-months-max: max-age,
          description: description
        }
      )
      (var-set milestone-counter (+ milestone-id u1))
      (ok milestone-id)
    )
  )
)

;; Admin function to add an activity recommendation
(define-public (add-activity (milestone-id uint) (activity-name (string-ascii 50)) (description (string-ascii 200)) (difficulty (string-ascii 10)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-UNAUTHORIZED))
    (asserts! (is-some (map-get? milestones { milestone-id: milestone-id })) (err ERR-INVALID-MILESTONE))
    (let ((activity-id (var-get activity-counter)))
      (map-insert activities
        { activity-id: activity-id }
        {
          milestone-id: milestone-id,
          activity-name: activity-name,
          description: description,
          difficulty: difficulty
        }
      )
      (var-set activity-counter (+ activity-id u1))
      (ok activity-id)
    )
  )
)

;; Record child milestone achievement
(define-public (record-achievement (child-id uint) (milestone-id uint) (notes (string-ascii 200)))
  (begin
    (asserts! (is-some (map-get? milestones { milestone-id: milestone-id })) (err ERR-INVALID-MILESTONE))
    (map-set child-progress
      { child-id: child-id, milestone-id: milestone-id }
      {
        achieved: true,
        date-achieved: block-height,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

;; Get all activities for a milestone
(define-read-only (get-milestone-activities (milestone-id uint))
  (ok (map-get? activities { activity-id: milestone-id }))
)

;; Check if child achieved a milestone
(define-read-only (is-milestone-achieved (child-id uint) (milestone-id uint))
  (match (map-get? child-progress { child-id: child-id, milestone-id: milestone-id })
    progress (ok (get achieved progress))
    (ok false)
  )
)

;; Get recommended activities based on age
(define-read-only (get-age-appropriate-milestones (age-months uint))
  (begin
    (asserts! (>= age-months u0) (err ERR-INVALID-AGE))
    (ok age-months)
  )
)

;; Get child progress for a specific milestone
(define-read-only (get-achievement-details (child-id uint) (milestone-id uint))
  (map-get? child-progress { child-id: child-id, milestone-id: milestone-id })
)

;; Get total milestones count
(define-read-only (get-milestone-count)
  (ok (var-get milestone-counter))
)

;; Get total activities count
(define-read-only (get-activity-count)
  (ok (var-get activity-counter))
)
