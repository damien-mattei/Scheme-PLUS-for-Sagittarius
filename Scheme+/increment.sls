#!r7rs
;; Translated from Scheme+ for Larceny (increment.sls) for Sagittarius.



(library (Scheme+ increment)

  (export
	incf
	add1)

  (import
	(only (rnrs)
	      + _ begin define-syntax set! syntax-rules ...)
	(Scheme+ sagittarius-compat))

  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

) ; end library
