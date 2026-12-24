#!r7rs
;; Translated from Scheme+ for Larceny (srfi-9.sls) for Sagittarius.
;; srfi-9.scm
;; Chez Scheme version (Chez Scheme 10)
;; define-record-type of SRFI 9 (the one of Guile and R7RS) : the define-record-type of Chez is the one of R6RS.
;;
;;   (define-record-type <name> (constructor field ...) predicate (field accessor [modifier]) ...)
;;
;; The constructor may take a part of the fields , in any order : the others are #f. The record is a record of Chez ,
;; named <name> , with all its fields mutable.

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


(library (Scheme+ srfi-9)

  (export define-record-type)

  (import
	(only (rnrs) fields mutable) ; the words of define-record-type
	(only (rnrs)
	      + ... _ append apply begin caddr cadr car cddr cdr cond datum->syntax define define-syntax else eq?
	 for-each if lambda length let let* list make-record-constructor-descriptor
	      make-record-type-descriptor map memp null? pair? quote record-accessor record-constructor
	      record-mutator record-predicate syntax syntax-case syntax-violation with-syntax)
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(only (Scheme+ sagittarius-names)
	      iota))

(define-syntax define-record-type
  (lambda (x)
    (syntax-case x ()
      ((_ type (constructor constructor-field ...) predicate field-spec ...)
       (let* ((specs (map (lambda (s) (syntax-case s () ((f a ...) #'(f a ...)))) #'(field-spec ...)))
	      (fields (map car specs))
	      (field-name (lambda (f) (syntax->datum f)))
	      (index-of (lambda (f)
			  (let loop ((fs fields) (i 0))
			    (cond ((null? fs) (syntax-violation 'define-record-type "not a field of the record" x f))
				  ((eq? (field-name (car fs)) (field-name f)) i)
				  (else (loop (cdr fs) (+ i 1)))))))
	      ;; the arguments of the constructor of Chez : a field given to the constructor of SRFI 9 , or #f
	      (arguments (map (lambda (f)
				(let ((given (memp (lambda (c) (eq? (field-name c) (field-name f)))
						   #'(constructor-field ...))))
				  (if given (car given) #'#f)))
			      fields))
	      (accessors (map (lambda (s i) (list (cadr s) i)) specs (iota (length specs))))
	      (modifiers (apply append
				(map (lambda (s i) (if (pair? (cddr s)) (list (list (caddr s) i)) '()))
				     specs (iota (length specs))))))
	 (for-each index-of #'(constructor-field ...)) ; checks the fields of the constructor
	 (with-syntax (((field ...) fields)
		       ((argument ...) arguments)
		       (((accessor index) ...) accessors)
		       (((modifier mindex) ...) modifiers)
		       (name (datum->syntax #'type (syntax->datum #'type))))
	   #'(begin
	       (define rtd
		 (make-record-type-descriptor 'name #f #f #f #f '#((mutable field) ...)))
	       (define type rtd) ; the type name is bound to the record type , as in Guile
	       (define rcd (make-record-constructor-descriptor rtd #f #f))
	       (define constructor
		 (let ((make (record-constructor rcd)))
		   (lambda (constructor-field ...) (make argument ...))))
	       (define predicate (record-predicate rtd))
	       (define accessor (record-accessor rtd index)) ...
	       (define modifier (record-mutator rtd mindex)) ...)))))))

) ; end library
