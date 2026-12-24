#!r7rs
;; Translated from Scheme+ for Larceny (larceny-compat.sls) for Sagittarius.
;; sagittarius-compat.sls
;; Sagittarius version (Sagittarius 0.9.15)
;; The libraries of Scheme+ for Sagittarius are translated from Scheme+ for Chez , itself translated from Scheme+ for Guile and
;; Scheme+ for Racket. This library gives them the forms and procedures of racket/base , of Guile and of SRFI 1 , 13 and
;; 69 they use and that R6RS does not have , or has with another meaning :
;;
;; - when , unless , cond , case and do with internal definitions in their bodies (as in Racket and Guile : R6RS refuses
;;   a define in their bodies) ; case compares with equal? , as in Racket ;
;; - error with the arguments of R7RS and Guile , (error "message" irritant ...) , and of Racket , (error 'who "message"
;;   v ...) : the error of R6RS is (error who message irritant ...) ;
;; - string-copy , string-copy! , vector-copy and vector-copy! with the arguments of R7RS : those of (scheme base) ;
;; - with-syntax , syntax->list and datum->syntax of Racket : from (Scheme+ sagittarius-syntax) ; syntax? and
;;   syntax-e from (Scheme+ sagittarius-datum) ; raise-syntax-error of Racket ;
;; - substring with end optional (Racket , Guile) ;
;; - the hash tables of Racket (make-hash , hash-ref with a default that can be a procedure , hash-set! ...) , of Guile
;;   (hashq-ref , hashq-set! , make-weak-key-hash-table) and of SRFI 69 (make-hash-table , hash-table? ,
;;   hash-table-ref ...) , on the hashtables of R6RS ;
;; - foldl of Racket (the procedure receives the elements then the accumulator) , for/fold , first ... fifth , last ,
;;   rest , and the procedures of SRFI 1 and 13 used by Scheme+ ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) and raise-exception of Guile ;
;; - void? : the unspecified object of Sagittarius ;
;; - procedure-name of Guile , from the one of Sagittarius ;
;; - the keywords of Racket and Guile (#:k) read by the reader of Scheme+ : string->keyword , keyword? ,
;;   keyword->string ; a keyword is a record written #:k ;
;; - the arrays of SRFI 25 : shape , make-array , array? , array-rank , array-start , array-end , array-ref and
;;   array-set! , the indexes given one by one or in a vector ;
;; - λ and define-syntax-rule (in Racket and Guile , not in R6RS).
;;
;; The names of Chez that Sagittarius lacks (add1 , format , iota , fl< , fxquotient ...) are in (Scheme+ sagittarius-names).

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


(library (Scheme+ sagittarius-compat)

  (export when unless cond case do
	  error
	  string-copy string-copy! vector-copy vector-copy! substring
	  with-syntax syntax? syntax-e syntax->list raise-syntax-error datum->syntax
	  make-hash hash? hash-ref hash-set! hash-has-key? hash-keys hashq-ref hashq-set! make-weak-key-hash-table
	  make-hash-table hash-table? hash-table-ref hash-table-ref/default hash-table-set! hash-table-delete!
	  hash-table-exists? hash-table-update! hash-table-update!/default hash-table-walk hash-table->alist
	  hash-table-keys hash-table-values hash-table-count
	  foldl for/fold first second third fourth fifth last rest empty empty? and-map
	  any every append-map map-in-order delete-duplicates take take-while drop span
	  string-index string-contains string-contains-ci string-prefix? string-suffix? string-null? string-map
	  displayln eprintf open-output-nowhere void? bytes? exact-integer? arithmetic-shift ->fl fx->fl
	  with-handlers exn:fail? exn-message raise-exception
	  procedure-name
	  port-next-location register-port-text! raise-read-error raise-read-eof-error
	  force-output list->u8vector
	  shape make-array array? array-rank array-start array-end array-ref array-set!
	  λ define-syntax-rule
	  string->keyword keyword? keyword->string)

  (import
	(only (rnrs) fields immutable nongenerative sealed) ; the words of define-record-type
	(only (rnrs)
	      * + - ... < <= = => > >= _ and append apply begin bitwise-arithmetic-shift bytevector? caar cadddr
	      caddr cadr car case-lambda cdar cddddr cddr cdr char-ci=? char=? char? condition-irritants
	      condition-message cons current-error-port current-output-port define define-record-type define-syntax
	      display else eq? equal-hash equal? eqv? even? exact? exists fixnum->flonum flush-output-port
	      for-each guard hashtable-contains? hashtable-delete! hashtable-entries hashtable-keys hashtable-ref
	      hashtable-set! hashtable-size hashtable-update! hashtable? identifier? if inexact integer?
	      irritants-condition? lambda length let let* let-values list list->string list->vector list-tail list?
	      make-custom-textual-output-port make-eq-hashtable make-eqv-hashtable make-hashtable make-vector map
	      member message-condition? newline not null? or pair? port-has-port-position?
	      port-position procedure? quote raise record-rtd record-type-descriptor record? reverse 
	      string->list string->symbol string-append string-hash string-length string-ref string=? string?
	      symbol? syntax syntax-case syntax-rules syntax-violation u8-list->bytevector values vector->list
	      vector-for-each vector-length vector-ref vector-set! vector?)
	(rename (only (rnrs) cond error substring)
	      (cond sagittarius:cond) (substring sagittarius:substring) (error sagittarius:error))
	(only (rnrs r5rs) quotient)
	(only (Scheme+ sagittarius-names) void)
	(only (scheme base) string-copy string-copy! vector-copy vector-copy!) ; the arguments of R7RS , exported again
	(only (rnrs) string=? char=? - > integer->char symbol->string)
	(only (rnrs) put-string)
	(only (clos user) define-method write-object) ; the way a record is written
	(rename (only (sagittarius compiler procedure) procedure-name) (procedure-name sagittarius:procedure-name))
	(only (rnrs) identifier-syntax ... _) ; for fx->fl
	(only (rnrs) condition make-who-condition make-message-condition make-syntax-violation ... _) ; for raise-syntax-error
	(except (Scheme+ sagittarius-syntax) syntax? syntax-e) ; exported again
	(only (Scheme+ sagittarius-datum) syntax? syntax-e syntax->datum) ; syntax? and syntax-e exported again
	(only (Scheme+ sagittarius-names)
	      andmap eq-hashtable-ref eq-hashtable-set! format last-pair list-head
	      make-weak-eq-hashtable))


;; ---------- forms with internal definitions in their bodies

(define-syntax when
  (syntax-rules ()
    ((_ test body ...) (if test (let () body ...)))))

(define-syntax unless
  (syntax-rules ()
    ((_ test body ...) (if test (void) (let () body ...)))))

(define-syntax cond
  (syntax-rules (else =>)
    ((_) (void))
    ((_ (else body ...)) (let () body ...))
    ((_ (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (cond clause ...))))
    ((_ (test) clause ...)
     (or test (cond clause ...)))
    ((_ (test body ...) clause ...)
     (if test (let () body ...) (cond clause ...)))))

;; case of Racket : the keys are compared with equal?
(define-syntax case
  (syntax-rules (else =>)
    ((_ key clause ...)
     (let ((k key)) (case-key k clause ...)))))

(define-syntax case-key
  (syntax-rules (else =>)
    ((_ k) (void))
    ((_ k (else => receiver)) (receiver k))
    ((_ k (else body ...)) (let () body ...))
    ((_ k ((datum ...) => receiver) clause ...)
     (if (member k '(datum ...)) (receiver k) (case-key k clause ...)))
    ((_ k ((datum ...) body ...) clause ...)
     (if (member k '(datum ...)) (let () body ...) (case-key k clause ...)))))

(define-syntax do
  (syntax-rules ()
    ((_ ((var init step ...) ...) (test expr ...) command ...)
     (let loop ((var init) ...)
       (if test
	   (do-body expr ...)
	   (begin
	     (do-body command ...)
	     (loop (do-step var step ...) ...)))))))

;; a body that can be empty : (void) , else (let () body ...) (R6RS wants the definitions of a body before its
;; expressions : (let () (void) body ...) would refuse a definition in the body)
(define-syntax do-body
  (syntax-rules ()
    ((_) (void))
    ((_ body ...) (let () body ...))))

(define-syntax do-step
  (syntax-rules ()
    ((_ var) var)
    ((_ var step) step)))


;; ---------- error : (error "message" irritant ...) of R7RS and Guile , (error 'who "message" v ...) of Racket ; the
;; message of R6RS is a plain string (Sagittarius writes it as it is when the error is not caught) : the format string of Racket
;; is formatted at once , and exn-message writes the irritants after the message

(define (error first . rest)
  (sagittarius:cond
   ((and (symbol? first) (pair? rest) (string? (car rest))) ; Racket : the message is a format string
    (sagittarius:error first (apply format (car rest) (cdr rest))))
   ((string? first)
    (apply sagittarius:error #f first rest))
   (else
    (apply sagittarius:error #f (format "~s" first) rest))))


;; ---------- strings and vectors with the arguments of R7RS

;; (substring s start [end]) : end optional , as in Racket and Guile
(define substring
  (case-lambda
    ((s start) (sagittarius:substring s start (string-length s)))
    ((s start end) (sagittarius:substring s start end))))

;; string-copy , string-copy! , vector-copy and vector-copy! : those of R7RS (scheme base) , exported again


;; ---------- syntax : with-syntax , syntax->list and datum->syntax are in (Scheme+ sagittarius-syntax) , syntax? and
;; syntax-e in (Scheme+ sagittarius-datum)

;; (raise-syntax-error name message [expr [sub-expr]]) : the condition of syntax-violation , made by hand
(define (raise-syntax-error name message . exprs)
  (raise (condition (make-who-condition name)
		    (make-message-condition message)
		    (make-syntax-violation (if (pair? exprs) (car exprs) #f)
					   (if (and (pair? exprs) (pair? (cdr exprs))) (cadr exprs) #f)))))

;; ---------- hash tables

;; SRFI 69 : (make-hash-table [equal? [hash]]) , an equal? table by default
(define make-hash-table
  (case-lambda
    (() (make-hashtable equal-hash equal?))
    ((same?) (make-hash-table same? #f))
    ((same? hash)
     (sagittarius:cond ((eq? same? eq?) (make-eq-hashtable))
		((eq? same? eqv?) (make-eqv-hashtable))
		((eq? same? string=?) (make-hashtable string-hash string=?))
		((eq? same? equal?) (make-hashtable equal-hash equal?))
		(hash (make-hashtable hash same?))
		(else (error "make-hash-table: give a hash procedure for" same?))))))

(define (hash-table? x) (hashtable? x))

(define no-value (list 'no-value)) ; a unique object

;; (hash-table-ref h key [failure [success]])
(define hash-table-ref
  (case-lambda
    ((h key) (hash-table-ref h key (lambda () (error "hash-table-ref: no value for key" key)) (lambda (v) v)))
    ((h key failure) (hash-table-ref h key failure (lambda (v) v)))
    ((h key failure success)
     (let ((v (hashtable-ref h key no-value)))
       (if (eq? v no-value) (failure) (success v))))))

(define (hash-table-ref/default h key default) (hashtable-ref h key default))
(define (hash-table-set! h key v) (hashtable-set! h key v))
(define (hash-table-delete! h key) (hashtable-delete! h key))
(define (hash-table-exists? h key) (hashtable-contains? h key))

;; (hash-table-update! h key proc [failure])
(define hash-table-update!
  (case-lambda
    ((h key proc) (hash-table-set! h key (proc (hash-table-ref h key))))
    ((h key proc failure) (hash-table-set! h key (proc (hash-table-ref h key failure))))))

(define (hash-table-update!/default h key proc default)
  (hashtable-update! h key proc default))

;; (hash-table-walk h proc) : proc receives the key and the value
(define (hash-table-walk h proc)
  (let-values (((keys values) (hashtable-entries h)))
    (vector-for-each proc keys values)))

(define (hash-table->alist h)
  (let-values (((keys values) (hashtable-entries h)))
    (map cons (vector->list keys) (vector->list values))))

(define (hash-table-keys h) (vector->list (hashtable-keys h)))
(define (hash-table-values h) (let-values (((keys values) (hashtable-entries h))) (vector->list values)))
(define (hash-table-count h) (hashtable-size h))

;; Racket : make-hash is an equal?-based mutable table ; the default of hash-ref is called when it is a procedure
(define (make-hash . assocs)
  (let ((h (make-hashtable equal-hash equal?)))
    (when (pair? assocs)
      (for-each (lambda (p) (hashtable-set! h (car p) (cdr p))) (car assocs)))
    h))

(define (hash? x) (hashtable? x))

(define (hash-ref h key . default)
  (let ((v (hashtable-ref h key no-value)))
    (sagittarius:cond ((not (eq? v no-value)) v)
	       ((null? default) (error "hash-ref: no value found for key" key))
	       ((procedure? (car default)) ((car default)))
	       (else (car default)))))

(define (hash-set! h key v) (hashtable-set! h key v))
(define (hash-has-key? h key) (hashtable-contains? h key))
(define (hash-keys h) (vector->list (hashtable-keys h)))

;; Guile : hashq-ref gives #f (or the default) for a missing key ; Sagittarius has no weak table : an eq table
(define (hashq-ref h key . default) (hashtable-ref h key (if (pair? default) (car default) #f)))
(define (hashq-set! h key v) (hashtable-set! h key v))
(define (make-weak-key-hash-table . size) (make-weak-eq-hashtable))


;; ---------- lists

;; (foldl proc init lst ...) of Racket : proc receives the elements then the accumulator
(define foldl
  (case-lambda
    ((proc init lst)
     (let loop ((acc init) (l lst))
       (if (null? l) acc (loop (proc (car l) acc) (cdr l)))))
    ((proc init . lsts)
     (let loop ((acc init) (ls lsts))
       (if (exists null? ls)
	   acc
	   (loop (apply proc (append (map car ls) (list acc))) (map cdr ls)))))))

;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
(define-syntax for/fold
  (syntax-rules ()
    ((_ ((acc init)) ((e lst)) body ...)
     (foldl (lambda (e acc) body ...) init lst))))

(define (first l) (car l))
(define (second l) (cadr l))
(define (third l) (caddr l))
(define (fourth l) (cadddr l))
(define (fifth l) (car (cddddr l)))
(define (last l) (car (last-pair l)))
(define (rest l) (cdr l))
(define empty '())
(define (empty? x) (null? x))
(define and-map andmap) ; Guile

;; SRFI 1
(define (any pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)))
	(and (pair? l) (or (pred (car l)) (loop (cdr l)))))
      (let loop ((ls lsts))
	(and (not (exists null? ls)) (or (apply pred (map car ls)) (loop (map cdr ls)))))))

(define (every pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (last #t))
	(if (null? l) last (let ((v (pred (car l)))) (and v (loop (cdr l) v)))))
      (let loop ((ls lsts) (last #t))
	(if (exists null? ls) last (let ((v (apply pred (map car ls)))) (and v (loop (map cdr ls) v)))))))

(define (append-map f . lsts) (apply append (apply map f lsts)))

;; map-in-order of SRFI 1 : the elements are processed from left to right (the order of map is not specified)
(define (map-in-order f . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (acc '()))
	(if (null? l) (reverse acc) (loop (cdr l) (cons (f (car l)) acc))))
      (let loop ((ls lsts) (acc '()))
	(if (exists null? ls) (reverse acc) (loop (map cdr ls) (cons (apply f (map car ls)) acc))))))

;; (delete-duplicates lst [=]) : the first occurrence is kept
(define (delete-duplicates lst . same)
  (let ((same? (if (pair? same) (car same) equal?)))
    (let loop ((l lst) (acc '()))
      (sagittarius:cond ((null? l) (reverse acc))
		 ((exists (lambda (x) (same? x (car l))) acc) (loop (cdr l) acc))
		 (else (loop (cdr l) (cons (car l) acc)))))))

(define (take l k) (list-head l k))
(define (drop l k) (list-tail l k))
(define (take-while pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (reverse acc))))
;; (span pred l) : two values , the longest prefix whose elements satisfy pred , and the rest
(define (span pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (values (reverse acc) l))))


;; ---------- strings : SRFI 13 and R7RS

;; (string-index s char-or-pred [start [end]]) : the index of the first character that matches , or #f
(define (string-index s c . range)
  (let ((match? (if (char? c) (lambda (x) (char=? x c)) c))
	(start (if (pair? range) (car range) 0))
	(end (if (and (pair? range) (pair? (cdr range))) (cadr range) (string-length s))))
    (let loop ((i start))
      (sagittarius:cond ((>= i end) #f)
		 ((match? (string-ref s i)) i)
		 (else (loop (+ i 1)))))))

;; (string-contains s1 s2) : the index in s1 where s2 begins , or #f
(define (search s1 s2 same?)
  (let ((n1 (string-length s1)) (n2 (string-length s2)))
    (let loop ((i 0))
      (sagittarius:cond ((> (+ i n2) n1) #f)
		 ((let check ((j 0)) (or (= j n2) (and (same? (string-ref s1 (+ i j)) (string-ref s2 j)) (check (+ j 1))))) i)
		 (else (loop (+ i 1)))))))
(define (string-contains s1 s2) (search s1 s2 char=?))
(define (string-contains-ci s1 s2) (search s1 s2 char-ci=?))

(define (string-prefix? prefix s)
  (let ((n (string-length prefix)))
    (and (<= n (string-length s)) (string=? prefix (substring s 0 n)))))
(define (string-suffix? suffix s)
  (let ((n (string-length suffix)) (m (string-length s)))
    (and (<= n m) (string=? suffix (substring s (- m n) m)))))
(define (string-null? s) (= (string-length s) 0))

;; (string-map proc s ...) of R7RS
(define (string-map proc s . ss)
  (list->string (apply map proc (string->list s) (map string->list ss))))


;; ---------- output and types

(define (displayln x . port) (apply display x port) (apply newline port))
(define (eprintf form . args) (display (apply format form args) (current-error-port)))
(define (open-output-nowhere)
  (make-custom-textual-output-port "nowhere" (lambda (s start count) count) #f #f #f))
(define (void? x) (eq? x (void)))
(define (bytes? x) (bytevector? x))
(define (exact-integer? x) (and (integer? x) (exact? x)))
(define (arithmetic-shift n k) (bitwise-arithmetic-shift n k))
(define (->fl x) (inexact x))
(define-syntax fx->fl (identifier-syntax fixnum->flonum)) ; a macro : the code is in the program
(define force-output ; Guile
  (case-lambda
    (() (flush-output-port (current-output-port)))
    ((port) (flush-output-port port))))
(define (list->u8vector l) (u8-list->bytevector l)) ; SRFI 4


;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

(define-syntax with-handlers
  (syntax-rules ()
    ((_ ((pred handler) ...) body ...)
     (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

(define (handler-of handlers e) ; the handler of the first predicate true for e , or #f
  (let loop ((hs handlers))
    (sagittarius:cond ((null? hs) #f)
	       (((caar hs) e) (cdar hs))
	       (else (loop (cdr hs))))))

(define (call-with-handlers handlers thunk)
  (guard (e ((handler-of handlers e) => (lambda (handler) (handler e))))
    (thunk)))

;; every error of Sagittarius is an exn:fail of Racket
(define (exn:fail? e) #t)
(define (exn-message e) ; the message , then the irritants written
  (if (message-condition? e)
      (apply string-append (condition-message e)
	     (if (irritants-condition? e) (map (lambda (i) (format " ~s" i)) (condition-irritants e)) '()))
      (format "~a" e)))

(define (raise-exception e) (raise e)) ; Guile


;; ---------- (procedure-name p) of Guile : the name of a procedure (a symbol) , #f when it is anonymous

;; Sagittarius gives a string for its own procedures ("car") , a symbol for the others , and a symbol not interned , written
;; #:lambda_x12 , for an anonymous one
(define (procedure-name p)
  (let ((name (sagittarius:procedure-name p)))
    (cond ((string? name) (string->symbol name))
	  ((and (symbol? name) (eq? name (string->symbol (symbol->string name)))) name)
	  (else #f))))


;; ---------- ports : (port-next-location port) gives the line , the column and the position (from 1) as in Racket ;
;; the line and the column only for a port given to register-port-text! ;
;; the ports of R6RS count only the position : the line and the column are #f

(define (port-next-location port)
  (let ((pos (and (port-has-port-position? port) (port-position port)))
	(starts (eq-hashtable-ref port-line-starts port #f)))
    (if (and pos starts)
	(let search ((lo 0) (hi (- (vector-length starts) 1))) ; the last line start <= pos
	  (if (= lo hi)
	      (values (+ lo 1) (- pos (vector-ref starts lo)) (+ pos 1))
	      (let ((mid (quotient (+ lo hi 1) 2)))
		(if (<= (vector-ref starts mid) pos) (search mid hi) (search lo (- mid 1))))))
	(values #f #f (and pos (+ pos 1))))))

;; R6RS : the ports have no line and no column ; (register-port-text! port text) , for a port opened on the string text
;; (open-input-string) , makes port-next-location give the line (from 1) and the column (from 0) of the position , as
;; port-count-lines! of Racket
(define port-line-starts (make-weak-eq-hashtable))

(define (register-port-text! port text)
  (let loop ((i 0) (starts '(0)))
    (sagittarius:cond ((= i (string-length text)) (eq-hashtable-set! port-line-starts port (list->vector (reverse starts))))
	       ((char=? (string-ref text i) #\newline) (loop (+ i 1) (cons (+ i 1) starts)))
	       (else (loop (+ i 1) starts)))))

;; errors of the reader (syntax/readerr of Racket)
(define (raise-read-error message source line column position span . rest)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))
(define (raise-read-eof-error message source line column position span)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))


;; ---------- the keywords : #:k of Racket and Guile , read by the reader of Scheme+ (SRFI 105 , SRFI 110) and written
;; #:k by write , display and pretty-print (the converted code is the code of Racket). One keyword by name (eq?).
(define-record-type keyword
  (fields name)
  (nongenerative scheme-plus-keyword)
  (sealed #t))

(define keywords (make-hashtable string-hash string=?))

(define (string->keyword s)
  (or (hashtable-ref keywords s #f)
      (let ((k (make-keyword (string-copy s))))
	(hashtable-set! keywords s k)
	k)))

(define (keyword->string k) (keyword-name k))

;; the way a keyword is written (a record is a class of CLOS in Sagittarius)
(define-method write-object ((k keyword) port) (put-string port "#:") (put-string port (keyword-name k)))

;; ---------- the arrays of SRFI 25 : a subset , the arrays of any rank stored by rows in a vector ; (shape lo1 hi1 lo2
;; hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set! are given one by one
;; or in a vector , array-set! takes the value after the indexes as in Racket

(define-record-type (array %make-array array?)
  (fields (immutable lows array-lows)
	  (immutable highs array-highs)
	  (immutable data array-data)))

(define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
  (unless (even? (length bounds)) (error "shape: an even number of bounds is required" bounds))
  bounds)

(define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
(define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

(define (make-array s . fill)
  (let* ((lows (shape-lows s))
	 (highs (shape-highs s))
	 (size (apply * (map - highs lows))))
    (%make-array (list->vector lows) (list->vector highs)
		 (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

(define (array-rank a) (vector-length (array-lows a)))
(define (array-start a k) (vector-ref (array-lows a) k))
(define (array-end a k) (vector-ref (array-highs a) k))

(define (array-index a indexes) ; the position in the data vector of the indexes (a list)
  (let ((lows (array-lows a)) (highs (array-highs a)))
    (unless (= (length indexes) (vector-length lows))
      (error "array: wrong number of indexes" indexes))
    (let loop ((k 0) (is indexes) (pos 0))
      (if (null? is)
	  pos
	  (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
	    (unless (and (exact-integer? i) (<= lo i) (< i hi))
	      (error "array: index out of range" i))
	    (loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

(define (indexes-list indexes) ; the indexes one by one or in a vector
  (if (and (= (length indexes) 1) (vector? (car indexes)))
      (vector->list (car indexes))
      indexes))

(define (array-ref a . indexes)
  (vector-ref (array-data a) (array-index a (indexes-list indexes))))

(define (array-set! a . indexes-and-value)
  (let* ((rev (reverse indexes-and-value))
	 (value (car rev))
	 (indexes (reverse (cdr rev))))
    (vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))


;; ---------- forms of Racket and Guile

(define-syntax λ
  (syntax-rules ()
    ((_ . rest) (lambda . rest))))

(define-syntax define-syntax-rule
  (syntax-rules ()
    ((_ (name . pattern) template)
     (define-syntax name (syntax-rules () ((_ . pattern) template))))))

) ; end library
