#!r7rs
;; Translated from Scheme+ for Larceny (return.sls) for Sagittarius.

(library (Scheme+ return)

  (export
	return
	return-rec
	current-return ; the continuations of the innermost def or lambda+ being called (used by def , defun , def-function , lambda+)
	current-return-rec)

  (import
	(only (rnrs)
	      _ ... define define-syntax if let quote syntax-rules)
	(only (scheme base) make-parameter)
	(Scheme+ sagittarius-compat))

(define err-string "can only be used inside def or lambda+")

;; Sagittarius has no fluid-let-syntax (Chez binds return and return-rec with it). def and lambda+ bind return and return-rec
;; with let-syntax on their body (the name made by datum->syntax in the context of the form) : a return written in the
;; body is this local binding (a call of the continuation). A return written in the template of another macro used in
;; the body is this global one : so def and lambda+ also put their continuation in the parameters current-return and
;; current-return-rec , and the global return calls it (as MIT Scheme). Out of def and lambda+ the parameter is #f : an
;; error , when the return is called (as in Chez).

(define current-return (make-parameter #f))
(define current-return-rec (make-parameter #f))

(define-syntax return-rec
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return-rec)))
	(if k
	    (k v ...)
	    (raise-syntax-error 'return-rec "can only be used inside def")))))) ; def+ and rec+ are deprecated

(define-syntax return
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return)))
	(if k
	    (k v ...)
	    (raise-syntax-error 'return err-string))))))

) ; end library
