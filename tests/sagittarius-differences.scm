;; sagittarius-differences.scm : the known differences of Sagittarius in the tests of Scheme+ (with Racket , the reference)
;; Each entry is (reason form expected actual) , the texts that (tests rackunit) writes for a failed check. A failed check
;; equal to an entry is counted as a known difference of Sagittarius , not as a failure ; a check that fails with another
;; value is a failure.
;; This file is part of Scheme+ for Sagittarius

;; (/ x 0) , x a flonum , 0 the exact zero : Racket raises exn:fail:contract:divide-by-zero , Sagittarius returns an infinity
;; or a NaN (as (/ 1.5 0.)) , with and without annotation : the check-exn of the test fails
(no-divide-by-zero-error
 "((λ () (p46-divide-on x i)))"
 "an-error"
 "no-error")

;; (expt -0.0 0.5) : an error in Sagittarius 0.9.15 (a defect) , 0.0 in Racket ; the flexpt of the annotation gives 0.0
(expt-of-minus-zero
 "(p43-pos -0.0 +nan.0)"
 "(error (\"\\\"integer\\\" required, but got 0.5\" . 0.5))"
 "(-0.0 -inf.0 0.0 +nan.0 +nan.0 +nan.0)")

;; an exact integer given for a variable declared flonum? : the annotated code uses the generic * of Sagittarius (fl* is 4 to 5
;; times slower) , that accepts it : no error (as in Guile , Gauche and s7)
(generic-operations
 "((lambda () (twice-on 2)))"
 "an-error"
 "no-error")
(generic-operations
 "((lambda () (p12-f1 2)))"
 "an-error"
 "no-error")
(generic-operations
 "((lambda () (p35-f 1 3 -4)))"
 "an-error"
 "no-error")
