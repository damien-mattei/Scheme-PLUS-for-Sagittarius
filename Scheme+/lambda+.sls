#!r7rs
;; Translated from Scheme+ for Larceny (lambda+.sls) for Sagittarius.

;; lambda+ : a lambda with return. The infix is written as everywhere between { } and converted by the reader at the
;; reading (lambda-x , the lambda+ of before , converts also its body at the expansion with $nfx$-rec).

(library (Scheme+ lambda+)

  (export
	lambda+)

  (import
	(only (rnrs)
	      ... _ call/cc define-syntax lambda not quote syntax syntax-case syntax-rules)
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(Scheme+ sagittarius-compat)
	(only (rnrs) let-syntax quasisyntax unsyntax syntax-rules ... _) ; for the return of Sagittarius (no fluid-let-syntax)
	(only (scheme base) parameterize)
	(only (Scheme+ return) return return-rec current-return current-return-rec)
	(Scheme+ lambda+-for-syntax))

	

	


	;; (define foo (lambda+ () 7))
	;; (foo)
	;; 7

	;; > (define foo (lambda+ () (return {3 * 5 + 2})
	;;                        'not_good))
	;; > (foo)
	;; 17

	;; the symbol sym is written in the datum d (the body of a lambda+) : the call/cc of return is made only when
	;; return is used (a return produced by another macro of the body is not seen)
	;; (meta ...) moved to (Scheme+ lambda+-for-syntax)

	(define-syntax lambda+
	  (lambda (stx)
  	    (syntax-case stx ()
	      ;; without return in its body : a lambda , no call/cc
	      ((_ <formals> <body> <body>* ...)
	       (not (uses-symbol? 'return (syntax->datum #'(<body> <body>* ...))))
	       #'(lambda <formals> <body> <body>* ...))

	      ;; formals can be a list of arguments, a list with a rest argument or only a rest argument
	      ;; (lambda+ (a b . L) ...)  (lambda+ L ...)  (lambda+ () ...)
	      ((_ <formals> <body> <body>* ...)

	       #`(lambda <formals>
		   (call/cc
		    (lambda (ret-id)
		      ;; In the body we adjust the 'return' keyword so that calls
		      ;; to 'return' are replaced with calls to the escape
		      ;; continuation.
		      (parameterize ((current-return ret-id))
 (let-syntax ((#,(datum->syntax stx 'return) (syntax-rules () ((_ vals (... ...)) (ret-id vals (... ...))))))
		       <body>
		       <body>*
		       ...)))))))))

	


 ; end module

) ; end library
