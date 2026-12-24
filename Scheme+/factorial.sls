#!r7rs
;; Translated from Scheme+ for Larceny (factorial.sls) for Sagittarius.

(library (Scheme+ factorial)

  (export
	!)

  (import
	(only (rnrs)
	      * - = define if ... _)
	(Scheme+ sagittarius-compat))

  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

) ; end library
