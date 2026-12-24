#!r7rs
;; Translated from Scheme+ for Larceny (larceny-syntax.sls) for Sagittarius.
;; sagittarius-syntax.sls
;; Sagittarius version (Sagittarius 0.9.15)
;; The syntax objects of Racket for the libraries of Scheme+ for Sagittarius : with-syntax of Racket (a raw symbol is converted
;; with datum->syntax) , syntax->list (#f when not a list) , datum->syntax with any syntax object as context (R6RS wants an
;; identifier) ; syntax? and syntax-e from (Scheme+ sagittarius-datum). (Scheme+ sagittarius-compat) exports them again.
;;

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

(library (Scheme+ sagittarius-syntax)

  (export with-syntax syntax? syntax-e syntax->list datum->syntax)

  (import (except (rnrs) with-syntax datum->syntax)
	  (rename (only (rnrs) datum->syntax) (datum->syntax sagittarius:datum->syntax))
	  (only (Scheme+ sagittarius-datum) syntax? syntax-e syntax-object->list))

;; (datum->syntax context datum) : the context can be any syntax object , as in Racket and Guile : the first identifier of
;; the syntax object (the keyword of a form) gives the context. The whole form that a macro receives contains raw symbols
;; in Sagittarius , only the parts matched by syntax-case are syntax objects : so the search goes through syntax-case
(define (datum->syntax context datum)
  (sagittarius:datum->syntax (if (identifier? context) context (first-identifier context)) datum))

(define (first-identifier s)
  (syntax-case s ()
    (x (identifier? #'x) #'x)
    ((a . b) (or (first-identifier #'a) (first-identifier #'b)))
    (#(a ...) (first-identifier #'(a ...)))
    (_ #f)))

;; syntax->list : a syntax object of Sagittarius is unwrapped , the syntax object of a list is a list
(define (syntax->list s) (syntax-object->list s))

;; with-syntax of Racket : the raw symbols of a value are converted with datum->syntax , in the lexical context of the
;; with-syntax form ; the syntax objects inside the value are kept , and the lists stay lists
(define (->syntax-like-racket ctx v)
  (let convert ((v v))
    (cond ((identifier? v) v)
	  ((symbol? v) (datum->syntax ctx v))
	  ((pair? v) (cons (convert (car v)) (convert (cdr v))))
	  ((vector? v) (list->vector (map convert (vector->list v))))
	  (else v))))

(define-syntax with-syntax
  (lambda (x)
    (syntax-case x ()
      ((k ((p e) ...) b1 b2 ...)
       #'(syntax-case (list (->syntax-like-racket #'k e) ...) ()
	   ((p ...) (let () b1 b2 ...)))))))

) ; end library
