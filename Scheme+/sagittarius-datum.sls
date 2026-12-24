#!r7rs
;; Translated from Scheme+ for Larceny (larceny-datum.sls) for Sagittarius.
;; sagittarius-datum.sls
;; Sagittarius version (Sagittarius 0.9.15)
;; The datum of a syntax object , for the libraries of Scheme+ that work on syntax objects and on raw data (the infix parser
;; is called at expansion time and by the converter). The macro expander of Sagittarius (van Tonder) gives unwrapped syntax
;; objects : the syntax object of a list is a list , only the identifiers are objects of their own (records). And
;; syntax->datum of (rnrs) refuses a raw symbol. So here :
;; - syntax-object? (and syntax? of Racket) : an identifier , or a pair or a vector that contains one ; a syntax object
;;   never contains a raw symbol : the search ends at the first symbol or identifier ;
;; - syntax->datum : the datum of a syntax object , of raw data , or of a list that mixes them ;
;; - syntax-object->list : the list of the syntax objects of a syntax list , #f when it is not a list ;
;; - syntax-e of Racket , used on identifiers and literals.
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

(library (Scheme+ sagittarius-datum)

  (export syntax-object? syntax-object->datum syntax-object->list
	  syntax? syntax-e ; syntax? and syntax-e of Racket , exported by (Scheme+ sagittarius-compat)
	  (rename (syntax-object->datum syntax->datum))) ; imported by the libraries of Scheme+

  (import (rnrs))

;; the first symbol or identifier found in x : 'identifier , 'symbol , or #f when there is none
(define (first-name x)
  (cond ((identifier? x) 'identifier)
	((symbol? x) 'symbol)
	((pair? x) (or (first-name (car x)) (first-name (cdr x))))
	((vector? x) (first-name (vector->list x)))
	(else #f)))

(define (syntax-object? x) (eq? (first-name x) 'identifier))

(define (syntax-object->datum x)
  (cond ((identifier? x) (syntax->datum x))
	((pair? x) (let ((a (syntax-object->datum (car x))) (d (syntax-object->datum (cdr x))))
		     (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x) (let ((l (map syntax-object->datum (vector->list x))))
		       (if (for-all eq? l (vector->list x)) x (list->vector l))))
	(else x)))

(define (syntax? x) (syntax-object? x))
(define (syntax-e s) (if (syntax-object? s) (syntax-object->datum s) s))
(define (syntax-object->list s) (and (list? s) s))

) ; end library
