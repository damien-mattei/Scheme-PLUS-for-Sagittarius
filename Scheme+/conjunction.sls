#!r7rs
;; Translated from Scheme+ for Larceny (conjunction.sls) for Sagittarius.

(library (Scheme+ conjunction)

  (export
	&&)

  (import
	(only (rnrs)
	      apply define else null? ... _)
	(Scheme+ sagittarius-compat))

	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

) ; end library
