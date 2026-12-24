#!r7rs
;; Translated from Scheme+ for Larceny (parser-common.sls) for Sagittarius.
;; known-binding? and skip-header without the modules and the regular expressions of Guile , the final pass of Chez
;; (the imports , the bodies , the vector literals) and the generic operations in place of fl+ , fx+ ... (as in Guile).
;; Sagittarius : the exports of the libraries and the conflicts with (Scheme+) in the table of (Scheme+ sagittarius-library-exports)
;; ; the gensyms written by their name.

;; parser-common.scm

;; What the two parsers of Scheme+ for Chez share : curly-infix2prefix4chez.scm (SRFI 105 , curly infix) and
;; sweet-infix2prefix4chez.scm (SRFI 110 , sweet-expressions) : the type annotation , the final pass of Chez , the check
;; of the assignments , the header of the file.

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


(library (SRFI-105 parser-common)

  (export
	annotate-or-remove-types
	check-assignments
	skip-header
	count-lines
	write-header write-form)

  (import
	(only (rnrs) char-general-category char>? exists)
	(only (rnrs)
	      + < <= = => > >= and append apply assoc assq begin bytevector? cadddr caddr cadr car case-lambda
	      cddddr cdddr cddr cdr char->integer char-alphabetic? char-numeric? char-whitespace? char=? char? cons
	      cons* current-error-port current-output-port define define-record-type define-syntax display else eq?
	      equal? exists filter find for-all for-each guard if lambda length let let* let*-values let-values
	      letrec letrec* list list-tail list? map memq memv newline not null? number->string or pair?
	      quasiquote quote reverse set! string string->list string->symbol string-append string-length
	      string-ref string=? symbol->string symbol? unquote unquote-splicing values vector-map vector? write
	      write-char ... _)
	(only (scheme base) get-output-string open-output-string parameterize)
	(only (Scheme+ sagittarius-names) pretty-print)
	(only (rnrs) call-with-string-output-port member ... _)
	(only (scheme base)
	      define-values)
	(only (Scheme+ sagittarius-names)
	      gensym? getenv list-head)
	(only (Scheme+ sagittarius-library-exports) library-exports-of scheme+-conflicts-of)
	
	(Scheme+ sagittarius-compat)
	(only (SRFI-105 annot+) annot-and-loops init-annot-data remove-types-and-annotation-markers insert-top-level-markers-in-module))


(define stderr (current-error-port))
(define stdout (current-output-port))

;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas ; then the final pass of
;; Sagittarius , unless the environment variable SCHEME_PLUS_SAGITTARIUS_NO_FINAL is set (the code of Racket , for the oracles)
;; the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) become the generic ones before the final
;; pass (generic-operations , as in Guile) ; a program without the annotation keeps the fl+ , fx+ ... that it writes
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define converted
    (cond ((null? forms) '()) ; only pragmas , no code
	  (annot-on-read?
	   (let* ((module-form? (and (null? (cdr forms)) ; the file is a single (module ...) form
				     (list? (car forms))
				     (not (null? (car forms)))
				     (eq? 'module (car (car forms)))))
		  (modul (if module-form?
			     (car forms)
			     `(module aschemeplusprogram chezscheme ,@forms)))) ; the annotation parser gets a module
	     (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	     (let ((annotated (annot-and-loops modul ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	       (if module-form?
		   (list annotated)
		   (cdddr annotated))))) ; remove the envelope : keep the forms of the file
	  (else
	   (remove-types-and-annotation-markers forms))))
  (if (getenv "SCHEME_PLUS_SAGITTARIUS_NO_FINAL")
      converted
      (sagittarius-final-pass (if annot-on-read? (map generic-operations converted) converted))))


;; ---------- the final pass of Chez
;; What Chez needs , and that Racket and Guile do not :
;; - the imports : a program (or a library) of Scheme+ imports (chezscheme) (or (rnrs) ...) and (Scheme+) , that both
;;   give define , if , do , when , unless , break : Chez refuses two bindings of a name. The names given by the
;;   imports of Scheme+ are removed (except) from the other imports. A name overloaded by the program (overload-operator
;;   , overload-procedure ...) is removed from the import that gives it (the program defines it) , and its overload form
;;   gets the library of the original (taken by a local import in (Scheme+ overload)) ;
;; - the bodies : Chez wants the definitions of a body before its expressions (Racket and Guile mix them) : an
;;   expression before a definition is written (define scheme+-dummy-N (begin expression (if #f #f))) , in the bodies
;;   (lambda , define , let , when , cond ...) and at the top of a library (a program of Chez mixes them) ;
;; - the vector literals : Chez refuses #(1 2) not quoted : written '#(1 2) out of the quoted data.

(define (sagittarius-final-pass forms)
  (if (and (= (length forms) 1) (library-form? (car forms)))
      (list (final-library (car forms)))
      (final-program forms)))

(define (library-form? f) ; (library name (export ...) (import ...) body ...)
  (and (list? f) (>= (length f) 4) (eq? (car f) 'library)
       (pair? (caddr f)) (eq? (car (caddr f)) 'export)
       (pair? (cadddr f)) (eq? (car (cadddr f)) 'import)))

(define (import-form? f) (and (list? f) (pair? f) (eq? (car f) 'import)))

(define (final-program forms)
  (let* ((forms (map (lambda (f) (binary-fixnum-operations (quote-vectors f))) forms))
	 (sets (apply append (map cdr (filter import-form? forms))))
	 (rewriting (imports-rewriting sets forms)))
    (map (lambda (f)
	   (if (import-form? f)
	       `(import ,@(map (car rewriting) (cdr f)))
	       (walk-bodies ((cdr rewriting) f))))
	 forms)))

(define (final-library lib)
  (let* ((body (map (lambda (f) (binary-fixnum-operations (quote-vectors f))) (cddddr lib)))
	 (imp (cadddr lib))
	 (rewriting (imports-rewriting (cdr imp) body)))
    `(library ,(cadr lib) ,(caddr lib)
	      (import ,@(map (car rewriting) (cdr imp)))
	      ,@(wrap-body (map (lambda (f) (walk-bodies ((cdr rewriting) f))) body)))))


;; ---------- the imports

;; the library of an import set
(define (import-set-library s)
  (if (and (pair? s) (memq (car s) '(only except rename prefix library for)) (pair? (cdr s)))
      (import-set-library (cadr s))
      s))

(define (scheme+-library? lib) (and (pair? lib) (eq? (car lib) 'Scheme+)))

;; the names exported by a library , #f when it is not known (Sagittarius : the table of (Scheme+ sagittarius-library-exports))
(define (library-names lib)
  (library-exports-of lib))

;; the names given by an import set , #f when unknown
(define (set-names s)
  (cond ((not (pair? s)) #f)
	((and (memq (car s) '(only except prefix rename for)) (pair? (cdr s)))
	 (let ((inner (set-names (cadr s))))
	   (and inner
		(case (car s)
		  ((only) (filter (lambda (n) (memq n inner)) (cddr s)))
		  ((except) (filter (lambda (n) (not (memq n (cddr s)))) inner))
		  ((prefix) (map (lambda (n) (string->symbol (string-append (symbol->string (caddr s)) (symbol->string n))))
				 inner))
		  ((rename) (map (lambda (n) (let ((r (assq n (cddr s)))) (if r (cadr r) n))) inner))
		  (else inner)))))
	((and (eq? (car s) 'library) (pair? (cdr s))) (library-names (cadr s)))
	((for-all symbol? s) (library-names s))
	(else #f)))

;; is the name n given by the import set s under its own name (not renamed , not prefixed) ?
(define (given-as-is? s n)
  (let loop ((s s))
    (cond ((and (pair? s) (memq (car s) '(rename prefix)) (pair? (cdr s))) #f)
	  ((and (pair? s) (memq (car s) '(only except for)) (pair? (cdr s))) (loop (cadr s)))
	  (else #t))))

(define overload-forms '(overload-operator overload-unary-operator overload-procedure))
(define overload-forms-previous
  '(define-overloaded-operator define-overload-existing-operator define-overload-existing-n-ary-associative-operator
    define-overload-existing-procedure define-overload-existing-n-arity-operator))
(define overload-forms-new
  '((define-overload-operator . define-overload-existing-operator)
    (define-overload-n-ary-associative-operator . define-overload-existing-n-ary-associative-operator)
    (define-overload-procedure . define-overload-existing-procedure)
    (define-overload-n-arity-operator . define-overload-existing-n-arity-operator)))
(define overload-forms-annot
  '(define-overload-existing-operator-annot define-overload-existing-n-ary-associative-operator-annot))

(define (overload-form? f)
  (and (list? f) (pair? f) (pair? (cdr f)) (symbol? (cadr f))
       (or (memq (car f) overload-forms) (memq (car f) overload-forms-previous) (assq (car f) overload-forms-new)
	   (memq (car f) overload-forms-annot))
       #t))

;; the names overloaded at the top of the forms (in their begin too)
(define (overloaded-names forms)
  (let loop ((fs forms) (names '()))
    (cond ((null? fs) (reverse names))
	  ((and (pair? (car fs)) (eq? (car (car fs)) 'begin) (list? (car fs)))
	   (loop (append (cdr (car fs)) (cdr fs)) names))
	  ((and (overload-form? (car fs)) (not (memq (cadr (car fs)) names)))
	   (loop (cdr fs) (cons (cadr (car fs)) names)))
	  (else (loop (cdr fs) names)))))

;; the names defined at the top of the forms (in their begin too) : a program or a library of Chez can not define a name
;; that it imports , the name is removed from the imports (scheme --script accepts it , compile-program refuses it)
(define (top-defined-names forms)
  (define (formals-head x) ; (f a b) , ((f a) b) (curried define) -> f
    (if (pair? x) (formals-head (car x)) x))
  (define (symbols x) ; a name or a list of names (<+ (a b) e) , (define-values (a b . c) e)
    (cond ((symbol? x) (list x))
	  ((pair? x) (append (symbols (car x)) (symbols (cdr x))))
	  (else '())))
  (define (record-names f) ; (define-record-type <t> (make f ...) t? (f t-f [set-t-f!]) ...) or R6RS
    (let ((spec (cadr f)) (rest (cddr f)))
      (if (pair? spec) ; R6RS : (define-record-type (t make-t t?) clause ...) : the accessors named by the clauses
	  (append (filter symbol? spec)
		  (apply append
			 (map (lambda (c)
				(if (and (pair? c) (eq? (car c) 'fields))
				    (apply append (map (lambda (fd) (if (pair? fd) (filter symbol? (cddr fd)) '())) (cdr c)))
				    '()))
			      rest)))
	  (append (list spec)
		  (if (and (pair? rest) (pair? (car rest))) (list (car (car rest))) (if (pair? rest) (list (car rest)) '()))
		  (if (and (pair? rest) (pair? (cdr rest))) (list (cadr rest)) '())
		  (if (and (pair? rest) (pair? (cdr rest)))
		      (apply append (map (lambda (fd) (if (pair? fd) (filter symbol? (cdr fd)) '())) (cddr rest)))
		      '())))))
  (let loop ((fs forms) (names '()))
    (if (null? fs)
	names
	(let ((f (car fs)))
	  (cond ((not (and (pair? f) (list? f) (pair? (cdr f)))) (loop (cdr fs) names))
		((eq? (car f) 'begin) (loop (append (cdr f) (cdr fs)) names))
		((memq (car f) '(define define-syntax def <+ define-values))
		 (loop (cdr fs) (append (if (memq (car f) '(<+ define-values)) (symbols (cadr f)) (list (formals-head (cadr f))))
					names)))
		((eq? (car f) 'declare) (loop (cdr fs) (append (filter symbol? (cdr f)) names)))
		((eq? (car f) 'define-record-type) (loop (cdr fs) (append (record-names f) names)))
		(else (loop (cdr fs) names)))))))

(define (library-name? x)
  (and (list? x) (pair? x) (for-all symbol? x) (library-names x) #t))

;; the rewriting of the imports for the import sets and the forms of a program or of a library : a pair of the rewriting
;; of an import set and of the rewriting of a top form (the overload forms of the imported names get their library) ;
;; the names defined by the forms are removed from the imports
(define (imports-rewriting sets forms)
  (let* ((names-of (map (lambda (s) (cons s (or (set-names s) '()))) sets))
	 (scheme+-sets (filter (lambda (s) (scheme+-library? (import-set-library s))) sets))
	 (scheme+-names (apply append (map (lambda (s) (cdr (assoc s names-of))) scheme+-sets)))
	 (overloaded (overloaded-names forms))
	 (defined (top-defined-names forms))
	 (providers (lambda (n) (filter (lambda (s) (memq n (cdr (assoc s names-of)))) sets)))
	 ;; the overloaded names imported : the import set that gives the original (one of (Scheme+) first)
	 (imported (filter (lambda (p) (cdr p))
			   (map (lambda (n)
				  (let ((ps (providers n)))
				    (cons n (or (find (lambda (s) (memq s scheme+-sets)) ps) (and (pair? ps) (car ps))))))
				overloaded)))
	 (renamed (filter (lambda (p) (not (given-as-is? (cdr p) (car p)))) imported)))
    (unless (null? renamed)
      (display "overload of an imported name renamed or prefixed by its import , not rewritten : " stderr)
      (write (map car renamed) stderr) (newline stderr))
    (let ((imported (filter (lambda (p) (not (memq p renamed))) imported)))
      ;; is the name n given by the import set s with the binding given by (Scheme+) ? (the same variable : fl+ ...)
      ;; Sagittarius : the names of a standard library with another binding are in the table (scheme+-conflicts-of)
      (define (same-binding? s n)
	(not (memq n (scheme+-conflicts-of (import-set-library s)))))
      (define (rewrite-set s)
	(let* ((given (cdr (assoc s names-of)))
	       (drop (filter (lambda (n)
			       (or (and (not (memq s scheme+-sets)) (memq n scheme+-names) (not (same-binding? s n)))
				   (assq n imported)
				   (memq n defined)))
			     given)))
	  (cond ((null? drop) s)
		((and (pair? s) (eq? (car s) 'except)) `(except ,(cadr s) ,@(cddr s) ,@drop))
		(else `(except ,s ,@drop)))))
      (define (rewrite-overload f)
	(let* ((k (car f)) (n (cadr f)) (args (cddr f)) (p (assq n imported)))
	  (if (or (not p) (member (import-set-library (cdr p)) '((rnrs) (rnrs base) (rnrs r5rs) (scheme base))))
	      f ; a new name , or a name of the standard libraries : the defaults of (Scheme+ overload)
	      (let ((lib (import-set-library (cdr p))))
		(cond ((memq k overload-forms)
		       (if (or (= (length args) 2)
			       (and (= (length args) 3) (not (library-name? (car args)))))
			   `(,k ,n ,lib ,@args)
			   f))
		      ((memq k overload-forms-previous) (if (null? args) `(,k ,n ,lib) f))
		      ((assq k overload-forms-new) => (lambda (q) (if (null? args) `(,(cdr q) ,n ,lib) f)))
		      ((memq k overload-forms-annot) (if (= (length args) 1) `(,k ,n ,@args ,lib) f))
		      (else f))))))
      (define (rewrite-form f)
	(cond ((overload-form? f) (rewrite-overload f))
	      ((and (pair? f) (eq? (car f) 'begin) (list? f)) `(begin ,@(map rewrite-form (cdr f))))
	      (else f)))
      (cons rewrite-set rewrite-form))))


;; ---------- the bodies

(define dummy-counter 0)

(define (new-dummy)
  (set! dummy-counter (+ dummy-counter 1))
  (string->symbol (string-append "scheme+-dummy-" (number->string dummy-counter))))

(define definition-heads
  '(define define* define-values define-syntax define-record-type define-syntax-rule define+ def defun declare defvar
    <+ ⥆ :+ +> +: ⥅ overload-operator overload-unary-operator overload-procedure import module alias meta))

(define (definition? f)
  (and (pair? f) (symbol? (car f))
       (or (memq (car f) definition-heads)
	   (let ((s (symbol->string (car f))))
	     (and (> (string-length s) 7) (string=? (substring s 0 7) "define-")))
	   (and (eq? (car f) 'begin) (list? f) (pair? (cdr f)) (for-all definition? (cdr f))))
       #t))

;; the forms of a body : each expression before the last definition is put in a definition
(define (wrap-body forms)
  (let ((last (let loop ((fs forms) (i 0) (last -1))
		(cond ((null? fs) last)
		      ((definition? (car fs)) (loop (cdr fs) (+ i 1) i))
		      (else (loop (cdr fs) (+ i 1) last))))))
    (let loop ((fs forms) (i 0) (acc '()))
      (cond ((null? fs) (reverse acc))
	    ((and (< i last) (not (definition? (car fs))))
	     (loop (cdr fs) (+ i 1) (cons `(define ,(new-dummy) (begin ,(car fs) (if #f #f))) acc)))
	    (else (loop (cdr fs) (+ i 1) (cons (car fs) acc)))))))

;; the forms not walked : data , macros (their templates)
(define not-walked '(quote quasiquote syntax quasisyntax syntax-rules syntax-case define-syntax let-syntax letrec-syntax
			   er-macro-transformer))

;; (head x ... body ...) : the body from the index i
(define (with-body x i)
  (if (> (length x) i)
      (append (list-head x i) (wrap-body (list-tail x i)))
      x))

(define (clauses-bodies clauses) ; (test body ...) , (test => f) kept
  (map (lambda (c)
	 (if (and (list? c) (>= (length c) 2) (not (eq? (cadr c) '=>)))
	     (cons (car c) (wrap-body (cdr c)))
	     c))
       clauses))

(define (walk-bodies x)
  (cond ((not (pair? x)) x)
	((not (list? x)) x)
	((memq (car x) not-walked) x)
	(else
	 (let ((x (map walk-bodies x))
	       (h (car x)))
	   (cond ((not (symbol? h)) x)
		 ((and (memq h '(define define* def defun define+)) (>= (length x) 3) (pair? (cadr x))) (with-body x 2))
		 ((memq h '(lambda λ lambda+ lambda* when unless parameterize with-syntax fluid-let fluid-let-syntax
				   let* letrec letrec* let-values let*-values letrec-values while for for-each-in))
		  (with-body x 2))
		 ((eq? h 'let) (with-body x (if (and (>= (length x) 3) (symbol? (cadr x))) 3 2)))
		 ((memq h '($+> begin-def)) (with-body x 1))
		 ((eq? h 'case-lambda) (cons h (clauses-bodies (cdr x))))
		 ((memq h '(cond condx)) (cons h (clauses-bodies (cdr x))))
		 ((and (eq? h 'case) (>= (length x) 2)) (cons* h (cadr x) (clauses-bodies (cddr x))))
		 ((and (eq? h 'guard) (>= (length x) 2) (pair? (cadr x)) (list? (cadr x)))
		  (with-body (cons* h (cons (car (cadr x)) (clauses-bodies (cdr (cadr x)))) (cddr x)) 2))
		 (else x))))))


;; ---------- the vector literals

(define (quote-vectors x)
  (cond ((or (vector? x) (bytevector? x)) (list 'quote x))
	((not (pair? x)) x)
	((memq (car x) not-walked) x)
	((and (eq? (car x) 'case) (list? x) (>= (length x) 2)) ; (case key ((datum ...) body ...) ...) : the data kept
	 (cons* 'case (quote-vectors (cadr x))
		(map (lambda (c) (if (pair? c) (cons (car c) (quote-vectors (cdr c))) c)) (cddr x))))
	((and (eq? (car x) 'match) (list? x) (>= (length x) 2)) ; (match e (pattern body ...) ...) : the patterns kept
	 (cons* 'match (quote-vectors (cadr x))
		(map (lambda (c) (if (pair? c) (cons (car c) (quote-vectors (cdr c))) c)) (cddr x))))
	(else (let loop ((l x)) ; a list , or a pair with a tail
		(cond ((pair? l) (cons (quote-vectors (car l)) (loop (cdr l))))
		      (else l))))))


;; Sagittarius : + - * / < > <= >= = are computed by the virtual machine itself , fl+ , fx+ ... are calls , 4 to 5 times
;; slower : the annotated code uses the original generic operations (orig-+ ... of Scheme+ : not an overloaded +). As in Guile ,
;; Gauche and s7 , a value that has not its declared type is then not an error
(define generic-of-typed
  '((fl+ . orig-+) (fl- . orig--) (fl* . orig-*) (fl/ . orig-/)
    (fl< . orig-<) (fl> . orig->) (fl<= . orig-<=) (fl>= . orig->=) (fl= . orig-=)
    (fx+ . orig-+) (fx- . orig--) (fx* . orig-*)
    (fx< . orig-<) (fx> . orig->) (fx<= . orig-<=) (fx>= . orig->=) (fx= . orig-=)
    (fl+/fx . orig-+) (fx/fl+ . orig-+) (fl-/fx . orig--) (fx/fl- . orig--) (fl*/fx . orig-*) (fx/fl* . orig-*)
    (fl//fx . orig-/) (fx/fl/ . orig-/)
    (fl</fx . orig-<) (fx/fl< . orig-<) (fl>/fx . orig->) (fx/fl> . orig->) (fl<=/fx . orig-<=) (fx/fl<= . orig-<=)
    (fl>=/fx . orig->=) (fx/fl>= . orig->=) (fl=/fx . orig-=) (fx/fl= . orig-=)))

(define (generic-operations x)
  (cond ((symbol? x) (let ((p (assq x generic-of-typed))) (if p (cdr p) x)))
	((not (pair? x)) x)
	((memq (car x) not-walked) x)
	((and (eq? (car x) 'case) (list? x) (>= (length x) 2)) ; (case key ((datum ...) body ...) ...) : the data kept
	 (cons* 'case (generic-operations (cadr x))
		(map (lambda (c) (if (pair? c) (cons (car c) (generic-operations (cdr c))) c)) (cddr x))))
	((and (memq (car x) '(fl≠ fx≠ fl≠/fx fx/fl≠)) (list? x) (= (length x) 3))
	 (list 'not (cons 'orig-= (map generic-operations (cdr x)))))
	(else (cons (generic-operations (car x)) (generic-operations (cdr x))))))


;; Sagittarius : fx+ , fx* and fx- of R6RS take two arguments (fx- one or two) , the annotation writes them n-ary (as fx+ of
;; Chez and Racket) : (fx+ a b c) -> (fx+ (fx+ a b) c) , out of the quoted data (the same checks of the fixnums at each
;; step)
(define (binary-fixnum-operations x)
  (cond ((not (pair? x)) x)
	((memq (car x) not-walked) x)
	((and (memq (car x) '(fx+ fx* fx-)) (list? x) (> (length x) 3))
	 (let ((args (map binary-fixnum-operations (cdr x))))
	   (let loop ((acc (list (car x) (car args) (cadr args))) (rest (cddr args)))
	     (if (null? rest)
		 acc
		 (loop (list (car x) acc (car rest)) (cdr rest))))))
	(else (let loop ((l x)) ; a list , or a pair with a tail
		(cond ((pair? l) (cons (binary-fixnum-operations (car l)) (loop (cdr l))))
		      (else l))))))


;; ---------- the check of the assignments
;; In Chez <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Chez , nor in Scheme+) is reported on stderr , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported library of the program can not
;; be known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → =: v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> +: ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; Sagittarius : a name of (rnrs) , (rnrs r5rs) ... , of a library of R7RS or of (Scheme+) (a variable or a syntactic
;; keyword) (Chez : (chezscheme) or (Scheme+))
(define known-libraries
  '((rnrs) (rnrs r5rs) (rnrs mutable-pairs) (rnrs mutable-strings) (rnrs eval) (scheme base) (scheme case-lambda) (scheme char) (scheme complex) (scheme cxr)
    (scheme eval) (scheme file) (scheme inexact) (scheme lazy) (scheme process-context) (scheme read) (scheme time)
    (scheme write) (Scheme+)))

(define (known-binding? name)
  (exists (lambda (lib) (let ((names (library-exports-of lib))) (and names (memq name names) #t))) known-libraries))

;; parser : the name of the parser , for the messages
(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (make-hash-table))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser stderr)
		  (display " : warning : " stderr)
		  (write n stderr)
		  (display " is assigned but defined nowhere in the program , in : " stderr)
		  (write form stderr) (newline stderr)
		  (display "  (in Sagittarius <- and := only assign : define it with <+ , define or declare)" stderr)
		  (newline stderr)))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (eq? (car target) '$bracket-apply$))
			  (for-all symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x))))))


;; ---------- the header of the file
;; Spaces and comments ; the directives #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or
;; SRFI-110) (a file written for Racket) skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110) ; the
;; first line of a script of Racket (#!...racket...) kept as a comment ; the first line of a script of Chez (#! /usr/bin/env
;; scheme --script) kept ; #!r6rs.
;; Chez : without the regular expressions of Guile.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define n (string-length text))
  (define (at? i s)
    (let ((k (string-length s)))
      (and (<= (+ i k) n) (string=? (substring text i (+ i k)) s))))
  (define (line-end i) ; the index after the end of the line (its newline)
    (let loop ((j i))
      (cond ((= j n) n)
	    ((char=? (string-ref text j) #\newline) (+ j 1))
	    (else (loop (+ j 1))))))
  (define (blanks-to-eol? i) ; only blanks from i to the end of the line
    (let loop ((j i))
      (cond ((= j n) #t)
	    ((char=? (string-ref text j) #\newline) #t)
	    ((memv (string-ref text j) '(#\space #\tab)) (loop (+ j 1)))
	    (else #f))))
  (define (line-contains? i s) ; s in the line from i
    (let ((e (line-end i)) (k (string-length s)))
      (let loop ((j i))
	(cond ((> (+ j k) e) #f)
	      ((string=? (substring text j (+ j k)) s) #t)
	      (else (loop (+ j 1)))))))
  (define (directive? i) ; #!curly-infix , #!sweet ... followed by a blank , a newline or a ;
    (exists (lambda (d)
	      (and (at? i d)
		   (let ((j (+ i (string-length d))))
		     (and (< j n) (memv (string-ref text j) '(#\space #\tab #\newline #\;)) #t))))
	    '("#!curly-infix" "#!sweet" "#!no-sweet" "#!fold-case" "#!no-fold-case" "#!chezscheme" "#!r6rs")))
  (let loop ((i 0) (r6rs? #f))
    (cond ((= i n) (values "" r6rs?))
	  ((char-whitespace? (string-ref text i)) (loop (+ i 1) r6rs?))
	  ((char=? (string-ref text i) #\;) (loop (line-end i) r6rs?))
	  ((and (at? i "#!curly-infix") (blanks-to-eol? (+ i 13))) (loop (line-end i) r6rs?))
	  ((or (at? i "#lang reader SRFI-105") (at? i "#lang reader SRFI-110")
	       (at? i "#reader SRFI-105") (at? i "#reader SRFI-110"))
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!") (not (directive? i)) (line-contains? i "racket")) ; a file written for Racket : kept as a comment
	   (display ";; " stdout)
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!r6rs") (blanks-to-eol? (+ i 6)))
	   (display "Detected R6RS code: #!r6rs" stderr) (newline stderr) (newline stderr)
	   (loop (line-end i) #t))
	  ((and (at? i "#!") (not (directive? i)) (< (+ i 2) n) (memv (string-ref text (+ i 2)) '(#\space #\/)))
	   ;; the first line of a script of Chez (#! /usr/bin/env scheme --script) : kept
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  (else (values (substring text i n) r6rs?)))))


;; ---------- the first line of the converted code : #!r7rs , else Sagittarius reads a name that begins with a colon (:= , :+) as a
;; keyword ; not for the oracles
(define (write-header port)
  (unless (getenv "SCHEME_PLUS_SAGITTARIUS_NO_FINAL") (display "#!r7rs" port) (newline port)))


;; ---------- the writer of the converted code
;; The pretty-print of Sagittarius , a gensym written by its name , and the code readable by Sagittarius and by Racket (the oracles
;; compare it to the code converted by Racket) :
;; - for the oracles only (SCHEME_PLUS_SAGITTARIUS_NO_FINAL , the code read by Racket) , the symbols and characters below ;
;;   else Sagittarius writes them (as it reads them) , and a keyword #:k of Racket is written as the symbol #:k (\x23;:k :
;;   Sagittarius does not read #:) ;
;; - a symbol that Chez writes with escapes (2htdp/batch-io as \x32;htdp/batch-io , { as \x7B; , a b as a\x20;b ...)
;;   is written between bars , |2htdp/batch-io| : the reader of Racket reads \x32;htdp/batch-io as a symbol followed by
;;   a comment (;) ; a symbol with a bar (|| of logiki) is written with backslashes , \|\| ;
;; - the characters that Racket can not read by the name written by Chez (#\alarm , #\esc , #\delete) are written
;;   #\xHH.
;; These atoms are replaced by marker symbols before pretty-print , then the markers by their text.
(define (write-form form port)
  ;; for the oracles (without the final pass) the code is read by Racket ; else by Sagittarius , that writes the symbols and
  ;; the characters as it reads them (\x7C; in a symbol , that Racket does not read ; Sagittarius does not read \|)
  (define racket-readable? (and (getenv "SCHEME_PLUS_SAGITTARIUS_NO_FINAL") #t))
  (define texts '()) ; (marker-name . text) ...
  (define (marker text)
    (let ((name (string-append "SCHEMEPLUSMARKER" (number->string (length texts)) "Z")))
      (set! texts (cons (cons name text) texts))
      (string->symbol name)))
  (define (char-has? str c) (exists (lambda (x) (char=? x c)) (string->list str)))
  (define (symbol-text s) ; #f when written as Chez writes it
    (let ((name (symbol->string s))
	  (sagittarius (call-with-string-output-port (lambda (p) (write s p)))))
      (cond ((or (string=? name sagittarius) (string=? name "")) #f)
	    ((char-has? name #\|) ; || of logiki : \|\| , read by Chez and by Racket (not between bars)
	     (and (for-all (lambda (c) (or (char=? c #\|) (char-alphabetic? c) (char-numeric? c) (memv c '(#\- #\_ #\& #\+ #\*))))
			   (string->list name))
		  (apply string-append (map (lambda (c) (if (char=? c #\|) "\\|" (string c))) (string->list name)))))
	    (else (string-append "|" name "|")))))
  (define (mark x)
    (cond ((and (symbol? x) (gensym? x)) (marker (symbol->string x))) ; its name
	  ((and racket-readable? (symbol? x) (symbol-text x)) => marker)
	  ;; the opening and closing signs of Unicode (n⁽²⁾) : Sagittarius writes them in a symbol and does not read them , except
	  ;; between bars
	  ((and (not racket-readable?) (symbol? x)
		(exists (lambda (c) (and (char>? c #\delete) (memq (char-general-category c) '(Ps Pe Pi Pf)) #t)) (string->list (symbol->string x))))
	   (marker (string-append "|" (symbol->string x) "|")))
	  ((and (not racket-readable?) (keyword? x)) ; #:k of Racket : Sagittarius does not read #: , the symbol #:k (Chez : a gensym)
	   (marker (call-with-string-output-port
		    (lambda (p) (write (string->symbol (string-append "#:" (keyword->string x))) p)))))
	  ((and racket-readable? (char? x) (memv x '(#\alarm #\esc #\delete)))
	   (marker (string-append "#\\x" (number->string (char->integer x) 16))))
	  ((pair? x) (cons (mark (car x)) (mark (cdr x))))
	  ((vector? x) (vector-map mark x))
	  (else x)))
  (let* ((marked (mark form))
	 (text (call-with-string-output-port (lambda (p) (pretty-print marked p)))))
    (display (if (null? texts) text (replace-markers text texts)) port)))

;; the text with each marker replaced by its text (the markers end by Z : no one is the beginning of another)
(define (replace-markers text texts)
  (let ((out (open-output-string)) (n (string-length text)) (k (string-length "SCHEMEPLUSMARKER")))
    (let loop ((i 0))
      (cond ((= i n) (get-output-string out))
	    ((and (<= (+ i k) n) (string=? (substring text i (+ i k)) "SCHEMEPLUSMARKER"))
	     (let find-z ((j (+ i k)))
	       (if (char=? (string-ref text j) #\Z)
		   (let ((p (assoc (substring text i (+ j 1)) texts)))
		     (display (if p (cdr p) (substring text i (+ j 1))) out)
		     (loop (+ j 1)))
		   (find-z (+ j 1)))))
	    (else (write-char (string-ref text i) out) (loop (+ i 1)))))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

) ; end library
