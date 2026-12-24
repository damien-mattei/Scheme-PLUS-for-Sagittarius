#!r7rs
;; Translated from Scheme+ for Larceny (for-next-step-for-syntax.sls) for Sagittarius.
;; The procedures used by the macros of (Scheme+ for-next-step) at expansion time (meta in Chez).

(library (Scheme+ for-next-step-for-syntax)

  (export
	named? scheme+-range-binding? uses-symbol?)

  (import
	(only (rnrs)
	      and begin car cdr define else eq? free-identifier=? identifier? if or pair? quote syntax vector->list
	      vector? ... _)
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(Scheme+ sagittarius-compat)
	(Scheme+ increment)
	(only (Scheme+ range) in-range reversed))

(define (named? id name)
  (and (identifier? id) (eq? (syntax->datum id) name)))

(define (uses-symbol? sym d)
    (cond ((eq? d sym) #t)
	  ((pair? d) (or (uses-symbol? sym (car d))
			 (uses-symbol? sym (cdr d))))
	  ((vector? d) (uses-symbol? sym (vector->list d)))
	  (else #f)))

;; is the identifier id the in-range (or the reversed) of the module (Scheme+ range) ?
  ;; Chez : free-identifier=? with the in-range and the reversed imported here from (Scheme+ range)
  (define (scheme+-range-binding? id name)
    (and (identifier? id)
	 (eq? (syntax->datum id) name)
	 (free-identifier=? id (if (eq? name 'in-range) #'in-range #'reversed))))

) ; end library
