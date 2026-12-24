#!r7rs
;; Translated from Scheme+ for Larceny (rackunit.sls) for Sagittarius.
;; rackunit.scm

;; Chez Scheme version , written for Scheme+ for Chez after (tests rackunit) of Scheme+ for CHICKEN.

;; The checks of Racket (rackunit) used by the tests of Scheme+ , for Chez. Guile runs them under SRFI 64 ; Chez has no
;; SRFI 64 : the checks are counted here , each failed check is printed with its form , the expected value and the
;; actual one , and (tests-report name) prints the counts and exits with the number of failures as status (0 : all
;; passed). The library gives also what the tests of Guile take from Racket , SRFI 1 and SRFI 8 , and that Chez has not
;; (struct , sqr , build-vector , fold , reduce , receive).

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

(library (tests rackunit)

  (export check-equal? check-not-equal? check-eq? check-eqv? check-true check-false check-not-false check-pred
	  check-= check-exn check-not-exn
	  exn:fail? exn:fail:contract? exn:fail:syntax? exn:fail:contract:divide-by-zero?
	  struct displayln void? sqr build-vector foldl fold reduce receive
	  check-result tests-report)

  (import
	(only (rnrs) fields immutable) ; the words of define-record-type
	(only (rnrs)
	      * + - ... <= = _ abs and append apply begin call-with-values car case-lambda cdr cond
	      condition-irritants condition-message cons datum->syntax define define-record-type define-syntax
	      display do else eq? equal? eqv? error exit flonum? fold-left guard if
	      > call-with-string-output-port member file-exists? call-with-input-file read eof-object? reverse when
	      irritants-condition? lambda let let* list make-vector map message-condition? min nan? newline not
	      null? number? or pair? quote record-accessor record-rtd record-type-field-names record-type-parent
	      record? set! string->symbol string-append symbol->string syntax syntax->datum syntax-case
	      syntax-rules vector-length vector-ref vector-set! vector? with-syntax write)
	(only (Scheme+ sagittarius-compat) foldl displayln void?))

  (define passes 0)
  (define fails 0)
  (define knowns 0) ; Sagittarius : the failed checks that are known differences of Sagittarius (sagittarius-differences.scm)

  ;; Sagittarius : the known differences of Sagittarius , (reason form expected actual) , read in sagittarius-differences.scm (the tests run
  ;; in the directory tests/ ; form , expected and actual are the texts written by write) ; none when the file is not
  ;; there
  (define known-differences
    (if (file-exists? "sagittarius-differences.scm")
	(call-with-input-file "sagittarius-differences.scm"
	  (lambda (port)
	    (let loop ((acc '()))
	      (let ((d (read port)))
		(if (eof-object? d) (reverse acc) (loop (cons (cdr d) acc)))))))
	'()))

  ;; the text written by write
  (define (written x) (call-with-string-output-port (lambda (port) (write x port))))

  ;; (check-result ok? form expected actual) : count the check , print it when it failed (and is not a known difference
  ;; of Sagittarius)
  (define (check-result ok? form expected actual)
    (cond (ok? (set! passes (+ passes 1)))
	  ((member (map written (list form expected actual)) known-differences)
	   (set! knowns (+ knowns 1)))
	  (else
	   (set! fails (+ fails 1))
	   (display "FAIL : ") (write form) (newline)
	   (display "     expected : ") (write expected) (newline)
	   (display "     actual   : ") (write actual) (newline))))

  ;; the counts of the checks , and the exit with the number of failures as status
  (define (tests-report name)
    (display name) (display " : ") (display passes) (display " checks passed , ") (display fails) (display " failed")
    (when (> knowns 0)
      (display " , ") (display knowns) (display " known differences of Sagittarius (tests/sagittarius-differences.scm)"))
    (newline)
    (exit (min fails 255)))

  ;; the equality of check-equal? : equal? , except that a NaN is equal to a NaN , as in Racket and Guile
  (define (same? a b)
    (cond ((and (pair? a) (pair? b)) (and (same? (car a) (car b)) (same? (cdr a) (cdr b))))
	  ((and (vector? a) (vector? b))
	   (and (= (vector-length a) (vector-length b))
		(let loop ((i 0))
		  (or (= i (vector-length a))
		      (and (same? (vector-ref a i) (vector-ref b i)) (loop (+ i 1)))))))
	  ((and (flonum? a) (flonum? b) (nan? a) (nan? b)) #t)
	  ;; Chez : two records of the same type are compared field by field , as by the equal? of Racket (transparent
	  ;; structures) and of Guile (the equal? of Chez compares them by eq?)
	  ((and (record? a) (record? b) (eq? (record-rtd a) (record-rtd b)))
	   (let loop ((rtd (record-rtd a)))
	     (or (not rtd)
		 (and (let ((n (vector-length (record-type-field-names rtd))))
			(let fields ((i 0))
			  (or (= i n)
			      (and (same? ((record-accessor rtd i) a) ((record-accessor rtd i) b))
				   (fields (+ i 1))))))
		      (loop (record-type-parent rtd))))))
	  (else (equal? a b))))

  ;; an error in the expression of a check is a failed check (as in SRFI 64)
  (define-syntax checked-value
    (syntax-rules ()
      ((_ expr) (guard (e (#t (list 'error (condition->message e)))) expr))))

  (define (condition->message e)
    (if (message-condition? e)
	(cons (condition-message e) (if (irritants-condition? e) (condition-irritants e) '()))
	e))

  (define-syntax check-equal?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x (checked-value expected)))
	 (check-result (same? a x) 'actual x a)))))

  (define-syntax check-not-equal?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (not (same? a x)) 'actual (list 'not x) a)))))

  (define-syntax check-eq?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (eq? a x) 'actual x a)))))

  (define-syntax check-eqv?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (eqv? a x) 'actual x a)))))

  (define-syntax check-true
    (syntax-rules ()
      ((_ expr . message) (let ((a (checked-value expr))) (check-result (eq? a #t) 'expr #t a)))))

  (define-syntax check-false
    (syntax-rules ()
      ((_ expr . message) (let ((a (checked-value expr))) (check-result (eq? a #f) 'expr #f a)))))

  (define-syntax check-not-false
    (syntax-rules ()
      ((_ expr . message)
       (let ((a (checked-value expr)))
	 (check-result (and a (not (and (pair? a) (eq? (car a) 'error)))) 'expr 'true a)))))

  (define-syntax check-pred
    (syntax-rules ()
      ((_ pred expr . message) (let ((a (checked-value expr))) (check-result (pred a) '(pred expr) 'true a)))))

  (define-syntax check-=
    (syntax-rules ()
      ((_ actual expected epsilon . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (and (number? a) (<= (abs (- a x)) epsilon)) 'actual x a)))))

  ;; Sagittarius does not call a procedure without side effect when its value is not used : the errors would be lost
  (define used #f)
  (define (use v) (set! used v))

  (define-syntax check-exn
    (syntax-rules ()
      ((_ predicate thunk . message)
       (check-result (guard (e (#t #t)) (use (thunk)) #f) '(thunk) 'an-error 'no-error))))

  (define-syntax check-not-exn
    (syntax-rules ()
      ((_ thunk . message)
       (check-result (guard (e (#t #f)) (use (thunk)) #t) '(thunk) 'no-error 'an-error))))

  (define (exn:fail? e) #t)
  (define (exn:fail:contract? e) #t)
  (define (exn:fail:syntax? e) #t)
  (define (exn:fail:contract:divide-by-zero? e) #t)

  ;; (struct name (field ...) option ...) of Racket : a record type struct:name , the constructor name , the predicate
  ;; name? and the accessors name-field ; the options (#:transparent) are ignored
  (define-syntax struct
    (lambda (stx)
      (syntax-case stx ()
	((_ name (field ...) option ...)
	 (let* ((n (symbol->string (syntax->datum #'name)))
		(id (lambda (str) (datum->syntax #'name (string->symbol str)))))
	   (with-syntax ((type (id (string-append "struct:" n)))
			 (pred (id (string-append n "?")))
			 ((accessor ...) (map (lambda (f) (id (string-append n "-" (symbol->string (syntax->datum f)))))
					      #'(field ...))))
	     #'(define-record-type (type name pred) (fields (immutable field accessor) ...))))))))

  (define (sqr x) (* x x))

  (define (build-vector n f)
    (let ((v (make-vector n)))
      (do ((i 0 (+ i 1))) ((= i n) v)
	(vector-set! v i (f i)))))

  ;; SRFI 1 : fold (one list or more) , reduce
  (define fold
    (case-lambda
      ((kons knil l) (fold-left (lambda (acc x) (kons x acc)) knil l))
      ((kons knil l . ls) (apply fold-left (lambda (acc . xs) (apply kons (append xs (list acc)))) knil l ls))))

  (define (reduce f ridentity l)
    (if (null? l) ridentity (fold f (car l) (cdr l))))

  ;; SRFI 8 : receive
  (define-syntax receive
    (syntax-rules ()
      ((_ formals expr body ...) (call-with-values (lambda () expr) (lambda formals body ...)))))

  ) ; end library
