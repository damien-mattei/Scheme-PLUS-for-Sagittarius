#!r7rs
;; Translated from Scheme+ for Larceny (little-greater-or-equal.sls) for Sagittarius.



(library (Scheme+ little-greater-or-equal)

  (export
	≤
	≥)

  (import
	(only (rnrs)
	      <= >= define ... _)
	(Scheme+ sagittarius-compat))


  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

) ; end library
