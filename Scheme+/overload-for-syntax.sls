#!r7rs
;; Translated from Scheme+ for Larceny (overload-for-syntax.sls) for Sagittarius.
;; The procedures used by the macros of (Scheme+ overload) at expansion time (meta in Chez). Sagittarius : the library names
;; and the default library of an existing name are found in the tables of the exports.
;; This file is part of Scheme+

(library (Scheme+ overload-for-syntax)

  (export
	already-overloaded? current-expression definition-expansion module-name? note-overloaded!
	operator-overload-kind overload-definition overload-expansion) ; overloaded-identifiers is assigned : not exported

  (import
	(only (rnrs)
	      ... => _ and begin cons define else exact exists for-all or free-identifier=? guard if lambda let list null? cdr car
	      list? memq not pair? quote set! symbol? syntax syntax-case syntax-violation)
	(only (Scheme+ sagittarius-names) void)
	(only (rnrs) find eq?)
	(only (rnrs eval) environment)
	(only (Scheme+ sagittarius-known-names) known-name-kind)
	(only (Scheme+ sagittarius-library-exports) library-exports-of)
	(only (Scheme+ overload-runtime) overloaded-procedure-of overload-add! library-value) ; in the templates
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(Scheme+ sagittarius-compat)
	(Scheme+ srfi-9))

;; Chez : the identifiers already overloaded (the next overloads of a name refer to the overloaded procedure already
  ;; defined) ; an identifier of the same binding is free-identifier=? to one of them (Guile : a table by module name)
  (define overloaded-identifiers '())

  (define (note-overloaded! id)
    (set! overloaded-identifiers (cons id overloaded-identifiers)))

  (define (already-overloaded? id)
    (exists (lambda (o) (free-identifier=? o id)) overloaded-identifiers))

  ;; in (overload-operator proc x funct (pred ...)) , is x a library name rather than the list of return values ?
  ;; a library name is a list of symbols naming a library of the tables , as (rnrs) , or that Sagittarius finds
  (define (module-name? stx)
    (let ((d (syntax->datum stx)))
      (and (pair? d)
	   (list? d)
	   (for-all symbol? d)
	   (or (library-exports-of d) (guard (c (#t #f)) (environment d) #t))
	   #t)))

  ;; the libraries of the existing names , in order (Chez : (chezscheme))
  (define default-libraries
    '((rnrs) (rnrs r5rs) (rnrs mutable-pairs) (rnrs mutable-strings) (scheme base) (scheme char) (scheme complex) (scheme cxr)
      (scheme inexact) (scheme lazy) (scheme process-context) (scheme read) (scheme time) (scheme write) (scheme file)
      (scheme case-lambda) (scheme eval)))

  ;; the first of the default libraries that exports the procedure sym , or #f (the tables of the exports : eval of an
  ;; unknown name writes a message on the output of Sagittarius , even when the exception is caught)
  (define (exporting-library sym)
    (and (eq? (known-name-kind sym) 'procedure)
	 (find (lambda (l) (let ((names (library-exports-of l))) (and names (memq sym names) #t))) default-libraries)))

  ;; the expression of the current procedure of the name proc-stx :
  ;; - the name itself when it is already overloaded (the next overloads add to it , even with a library given) ;
  ;; - the value of the name in the given library , taken by eval when the program starts (library-value : Sagittarius has no
  ;;   local import ; 0.2 ms by name) ;
  ;; - the value of the name in the first default library that exports it : the program that overloads it does not import
  ;;   it (except) , and defines it ;
  ;; - else the value of the name if it has one , #f for a new name (the reference to a variable not yet defined
  ;;   raises an exception , in a safe mode of Chez)
  (define (current-expression proc-stx module-stx)
    (define sym (syntax->datum proc-stx))
    (cond ((already-overloaded? proc-stx) proc-stx)
	  (module-stx (with-syntax ((proc (datum->syntax #'here sym)) (module (datum->syntax #'here (syntax->datum module-stx))))
			#'(library-value 'module 'proc)))
	  ((exporting-library sym)
	   => (lambda (library)
		(with-syntax ((proc (datum->syntax #'here sym)) (library (datum->syntax #'here library)))
		  #'(library-value 'library 'proc))))
	  (else (with-syntax ((proc proc-stx)) #'(guard (c (#t #f)) proc)))))

  ;; a definition of proc : (define proc expr) the first time , expr alone in a definition of a new name the next times
  ;; (Chez refuses two definitions of a name in a body or a program) : expr adds the overload to the overloaded
  ;; procedure of proc , in its state , and returns it ; proc is not assigned (a library can not export an assigned
  ;; variable , a program can not assign an imported one)
  (define (overload-definition proc-stx first? expr-stx)
    (with-syntax ((proc proc-stx) (expr expr-stx))
      (if first?
	  #'(define proc expr)
	  #'(define overload-dummy (begin expr (void))))))

  ;; (define proc (overload-add! <current> 'proc kind overload-kind funct (list pred ...)))
  (define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
    (syntax-case preds-stx ()
      ((pred ...) #t)
      (_ (syntax-violation 'overload "expected a list of predicates" stx preds-stx)))
    (let ((first? (not (already-overloaded? proc-stx)))
	  (current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind))
		    (overload-kind (datum->syntax proc-stx overload-kind))
		    (funct funct-stx) ((pred ...) preds-stx))
	(overload-definition proc-stx first?
			     #'(overload-add! current 'proc 'kind 'overload-kind funct (list pred ...))))))

  ;; the kind of an overload of an operator from its predicates : 1 predicate n-ary , 2 predicates binary
  (define (operator-overload-kind stx preds-stx)
    (syntax-case preds-stx ()
      ((pred) 'n-ary)
      ((pred1 pred2) 'exact)
      (_ (syntax-violation 'overload-operator
			   "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			   stx preds-stx))))

  ;; (define proc <the overloaded procedure , without overload yet>) : the first step of the old macros
  (define (definition-expansion proc-stx module-stx kind)
    (let ((first? (not (already-overloaded? proc-stx)))
	  (current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind)))
	(overload-definition proc-stx first? #'(overloaded-procedure-of current 'proc 'kind)))))

) ; end library
