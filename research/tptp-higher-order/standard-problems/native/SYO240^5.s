% SZS status Theorem for SYO240^5
% SZS output start Proof for SYO240^5

thf(a_type,type,
    a: $tType ).

thf(b_type,type,
    b: $tType ).

thf(cK,type,
    cK: ( a > b > $o ) > a > b > $o ).
thf(cTHM2B,conjecture,( ! [Xu: a > b > $o,Xv: a > b > $o] :
        ( ! [Xx: a,Xy: b] :
            ( ( Xu @ Xx @ Xy )
           => ( Xv @ Xx @ Xy ) )
       => ! [Xx: a,Xy: b] :
            ( ( cK @ Xu @ Xx @ Xy )
           => ( cK @ Xv @ Xx @ Xy ) ) )
   => ? [Xu: a > b > $o] :
        ( ( cK @ Xu )
        = Xu ) ),file('SYO240^5.p',cTHM2B)).

thf(fixed_lower,plain,(! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((! [A: a,B: b] : (((((^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y)))))) @ A @ B)) => ((V @ A @ B))))))))),
    inference(definition_elimination,[status(thm)],[])).

thf(fixed_closed,plain,(((! [U: a > b > $o,V: a > b > $o] : ((((! [A: a,B: b] : ((((U @ A @ B)) => ((V @ A @ B)))))) => ((! [A: a,B: b] : (((((cK @ U) @ A @ B)) => (((cK @ V) @ A @ B))))))))) => ((! [A: a,B: b] : (((((cK @ (^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y))))))) @ A @ B)) => (((^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y)))))) @ A @ B)))))))),
    inference(monotonicity,[status(thm)],[fixed_lower])).

thf(fixed_reverse,plain,(((! [U: a > b > $o,V: a > b > $o] : ((((! [A: a,B: b] : ((((U @ A @ B)) => ((V @ A @ B)))))) => ((! [A: a,B: b] : (((((cK @ U) @ A @ B)) => (((cK @ V) @ A @ B))))))))) => ((! [A: a,B: b] : (((((^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y)))))) @ A @ B)) => (((cK @ (^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y))))))) @ A @ B)))))))),
    inference(monotonicity,[status(thm)],[fixed_lower,fixed_closed])).

thf(fixed_equality,plain,(((! [U: a > b > $o,V: a > b > $o] : ((((! [A: a,B: b] : ((((U @ A @ B)) => ((V @ A @ B)))))) => ((! [A: a,B: b] : (((((cK @ U) @ A @ B)) => (((cK @ V) @ A @ B))))))))) => (((cK @ (^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y))))))) = (^ [X:a,Y:b] : (! [V: a > b > $o] : ((((! [A: a,B: b] : (((((cK @ V) @ A @ B)) => ((V @ A @ B)))))) => ((V @ X @ Y)))))))))),
    inference(functional_extensionality,[status(thm)],[fixed_closed,fixed_reverse])).

thf(fixed_point,plain,(( ! [Xu: a > b > $o,Xv: a > b > $o] :
        ( ! [Xx: a,Xy: b] :
            ( ( Xu @ Xx @ Xy )
           => ( Xv @ Xx @ Xy ) )
       => ! [Xx: a,Xy: b] :
            ( ( cK @ Xu @ Xx @ Xy )
           => ( cK @ Xv @ Xx @ Xy ) ) )
   => ? [Xu: a > b > $o] :
        ( ( cK @ Xu )
        = Xu ) )),
    inference(exists_introduction,[status(thm)],[fixed_equality])).

% SZS output end Proof for SYO240^5
