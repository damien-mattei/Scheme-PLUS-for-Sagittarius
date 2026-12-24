#!r7rs
;; Translated from Scheme+ for Larceny (bench-common.sls) for Sagittarius.
;; bench-common.sls : what the benchmarks of Scheme+ for Sagittarius share (translated from bench-common.ss of Scheme+ for
;; Chez) : build-vector of Racket (R6RS has not it) , and the measure : the median of 7 times in ms , after a warm-up , printed with the result. The garbage collector is not started
;; before each measure.
;; Author: Damien Mattei

(library (bench-common)
  (export build-vector run-benchmarks)
  (import (rnrs) (only (scheme time) current-jiffy jiffies-per-second))

  (define (build-vector n f)
    (let ((v (make-vector n)))
      (do ((i 0 (fx+ i 1))) ((fx=? i n) v)
	(vector-set! v i (f i)))))

  (define (median l) (list-ref (list-sort < l) (div (length l) 2)))

  (define (ms) ; the time in ms , by the jiffies of R7RS
    (div (* 1000 (current-jiffy)) (jiffies-per-second)))

  (define (measure thunk) ; the median of 7 times in ms , after a warm-up , and the result
    (thunk)
    (let loop ((k 0) (times '()))
      (if (= k 7)
	  (values (median times) (thunk))
	  (let* ((t0 (ms)) (r (thunk)) (t1 (ms)))
	    (loop (+ k 1) (cons (- t1 t0) times))))))

  ;; the four benchmarks with the arguments of run-benchmarks.rkt , one line each : version ; benchmark ; time ; result
  (define (run-benchmarks version bench-float bench-matrix bench-integer bench-trapezoid)
    (for-each (lambda (name proc args)
		(let-values (((t r) (measure (lambda () (apply proc args)))))
		  (for-each display (list version " ; " name " ; " t " ; "))
		  (write r)
		  (newline)))
	      '("floats (Horner , sigmoid)" "product of matrices 200x200" "integers (Syracuse)" "trapezoids")
	      (list bench-float bench-matrix bench-integer bench-trapezoid)
	      '((20000000) (200 20) (1000000) (20000000)))))
