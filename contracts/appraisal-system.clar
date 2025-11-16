(define-map land-assessments
  { property-id: uint }
  {
    owner: principal,
    soil-quality: uint,
    acreage: uint,
    irrigation-capability: bool,
    assessed-value: uint,
    assessment-date: uint
  }
)

(define-map operation-analysis
  { operation-id: uint }
  {
    property-id: uint,
    annual-revenue: uint,
    operating-costs: uint,
    crop-type: (string-ascii 50),
    yield-history: uint,
    profitability-score: uint
  }
)

(define-map income-evaluations
  { evaluation-id: uint }
  {
    operation-id: uint,
    three-year-avg-income: uint,
    debt-service-coverage: uint,
    income-stability: uint,
    evaluation-timestamp: uint
  }
)

(define-map appraisal-reports
  { report-id: uint }
  {
    property-id: uint,
    appraiser: principal,
    total-valuation: uint,
    land-value-pct: uint,
    operation-value-pct: uint,
    income-value-pct: uint,
    report-timestamp: uint,
    status: (string-ascii 20)
  }
)

(define-data-var assessment-counter uint u0)
(define-data-var operation-counter uint u0)
(define-data-var evaluation-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var timestamp-seed uint u0)

(define-constant contract-owner tx-sender)
(define-constant min-soil-quality u40)
(define-constant min-acreage u1)

(define-public (create-land-assessment
  (property-id uint)
  (soil-quality uint)
  (acreage uint)
  (irrigation-capability bool)
  (assessed-value uint)
)
  (let ((assessment-id (var-get assessment-counter)))
    (asserts! (>= soil-quality min-soil-quality) (err u101))
    (asserts! (>= acreage min-acreage) (err u102))
    (map-set land-assessments
      { property-id: property-id }
      {
        owner: tx-sender,
        soil-quality: soil-quality,
        acreage: acreage,
        irrigation-capability: irrigation-capability,
        assessed-value: assessed-value,
        assessment-date: (var-get timestamp-seed)
      }
    )
    (var-set assessment-counter (+ assessment-id u1))
    (var-set timestamp-seed (+ (var-get timestamp-seed) u1))
    (ok assessment-id)
  )
)

(define-public (record-operation-analysis
  (property-id uint)
  (annual-revenue uint)
  (operating-costs uint)
  (crop-type (string-ascii 50))
  (yield-history uint)
)
  (let ((operation-id (var-get operation-counter)))
    (asserts! (> annual-revenue u0) (err u201))
    (asserts! (< operating-costs annual-revenue) (err u202))
    (map-set operation-analysis
      { operation-id: operation-id }
      {
        property-id: property-id,
        annual-revenue: annual-revenue,
        operating-costs: operating-costs,
        crop-type: crop-type,
        yield-history: yield-history,
        profitability-score: (/ (- annual-revenue operating-costs) annual-revenue)
      }
    )
    (var-set operation-counter (+ operation-id u1))
    (var-set timestamp-seed (+ (var-get timestamp-seed) u1))
    (ok operation-id)
  )
)

(define-public (evaluate-income
  (operation-id uint)
  (three-year-avg-income uint)
  (debt-service-coverage uint)
  (income-stability uint)
)
  (let ((evaluation-id (var-get evaluation-counter)))
    (asserts! (>= debt-service-coverage u120) (err u301))
    (asserts! (<= income-stability u100) (err u302))
    (map-set income-evaluations
      { evaluation-id: evaluation-id }
      {
        operation-id: operation-id,
        three-year-avg-income: three-year-avg-income,
        debt-service-coverage: debt-service-coverage,
        income-stability: income-stability,
        evaluation-timestamp: (var-get timestamp-seed)
      }
    )
    (var-set evaluation-counter (+ evaluation-id u1))
    (var-set timestamp-seed (+ (var-get timestamp-seed) u1))
    (ok evaluation-id)
  )
)

(define-public (generate-appraisal-report
  (property-id uint)
  (operation-id uint)
  (evaluation-id uint)
  (total-valuation uint)
)
  (let (
    (report-id (var-get report-counter))
    (land-val (/ total-valuation u3))
    (op-val (/ total-valuation u3))
    (inc-val (- total-valuation (+ land-val op-val)))
  )
    (map-set appraisal-reports
      { report-id: report-id }
      {
        property-id: property-id,
        appraiser: tx-sender,
        total-valuation: total-valuation,
        land-value-pct: (/ land-val total-valuation),
        operation-value-pct: (/ op-val total-valuation),
        income-value-pct: (/ inc-val total-valuation),
        report-timestamp: (var-get timestamp-seed),
        status: "completed"
      }
    )
    (var-set report-counter (+ report-id u1))
    (var-set timestamp-seed (+ (var-get timestamp-seed) u1))
    (ok report-id)
  )
)

(define-read-only (get-land-assessment (property-id uint))
  (map-get? land-assessments { property-id: property-id })
)

(define-read-only (get-operation-analysis (operation-id uint))
  (map-get? operation-analysis { operation-id: operation-id })
)

(define-read-only (get-income-evaluation (evaluation-id uint))
  (map-get? income-evaluations { evaluation-id: evaluation-id })
)

(define-read-only (get-appraisal-report (report-id uint))
  (map-get? appraisal-reports { report-id: report-id })
)

