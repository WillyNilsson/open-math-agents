% SZS status Theorem for SYO336^5
% SZS output start Proof for SYO336^5

thf(cS,type,
    cS: $i > $i ).

thf(cDOUBLE,type,
    cDOUBLE: $i > $i > $o ).

thf(cHALF,type,
    cHALF: $i > $i > $o ).

thf(c0,type,
    c0: $i ).
thf(cTRY_4,conjecture,( ( ( cDOUBLE @ c0 @ c0 )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xp: $i > $i > $o,Xq: $i > $i > $o,Xu: $i,Xv: $i] :
          ( ( ( cHALF @ Xu @ Xv )
            & ( Xp @ c0 @ c0 )
            & ( Xq @ c0 @ c0 )
            & ( Xp @ ( cS @ c0 ) @ c0 )
            & ( Xq @ ( cS @ c0 ) @ c0 )
            & ! [Xx: $i,Xy: $i] :
                ( ( ( Xp @ Xx @ Xy )
                  & ( Xq @ Xx @ Xy ) )
               => ( ( Xp @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) )
                  & ( Xq @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) ) ) ) )
         => ( ( Xp @ Xu @ Xv )
            & ( Xq @ Xu @ Xv ) ) ) )
   => ! [Xu: $i,Xv: $i] :
        ( ( cHALF @ Xu @ Xv )
       => ( ( cDOUBLE @ Xv @ Xu )
          | ( cDOUBLE @ ( cS @ Xv ) @ ( cS @ Xu ) ) ) ) ),file('SYO336^5.p',cTRY_4)).

thf(half_zero,plain,(((( ( cDOUBLE @ c0 @ c0 )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xp: $i > $i > $o,Xq: $i > $i > $o,Xu: $i,Xv: $i] :
          ( ( ( cHALF @ Xu @ Xv )
            & ( Xp @ c0 @ c0 )
            & ( Xq @ c0 @ c0 )
            & ( Xp @ ( cS @ c0 ) @ c0 )
            & ( Xq @ ( cS @ c0 ) @ c0 )
            & ! [Xx: $i,Xy: $i] :
                ( ( ( Xp @ Xx @ Xy )
                  & ( Xq @ Xx @ Xy ) )
               => ( ( Xp @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) )
                  & ( Xq @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) ) ) ) )
         => ( ( Xp @ Xu @ Xv )
            & ( Xq @ Xu @ Xv ) ) ) )) => (((^ [X:$i,Y:$i] : ((cDOUBLE @ Y @ X) | (cDOUBLE @ (cS @ Y) @ (cS @ X)))) @ c0 @ c0)))),
    inference(conjunction_elimination,[status(thm)],[])).

thf(half_one,plain,(((( ( cDOUBLE @ c0 @ c0 )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xp: $i > $i > $o,Xq: $i > $i > $o,Xu: $i,Xv: $i] :
          ( ( ( cHALF @ Xu @ Xv )
            & ( Xp @ c0 @ c0 )
            & ( Xq @ c0 @ c0 )
            & ( Xp @ ( cS @ c0 ) @ c0 )
            & ( Xq @ ( cS @ c0 ) @ c0 )
            & ! [Xx: $i,Xy: $i] :
                ( ( ( Xp @ Xx @ Xy )
                  & ( Xq @ Xx @ Xy ) )
               => ( ( Xp @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) )
                  & ( Xq @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) ) ) ) )
         => ( ( Xp @ Xu @ Xv )
            & ( Xq @ Xu @ Xv ) ) ) )) => (((^ [X:$i,Y:$i] : ((cDOUBLE @ Y @ X) | (cDOUBLE @ (cS @ Y) @ (cS @ X)))) @ (cS @ c0) @ c0)))),
    inference(modus_ponens,[status(thm)],[])).

thf(half_step,plain,(((( ( cDOUBLE @ c0 @ c0 )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xp: $i > $i > $o,Xq: $i > $i > $o,Xu: $i,Xv: $i] :
          ( ( ( cHALF @ Xu @ Xv )
            & ( Xp @ c0 @ c0 )
            & ( Xq @ c0 @ c0 )
            & ( Xp @ ( cS @ c0 ) @ c0 )
            & ( Xq @ ( cS @ c0 ) @ c0 )
            & ! [Xx: $i,Xy: $i] :
                ( ( ( Xp @ Xx @ Xy )
                  & ( Xq @ Xx @ Xy ) )
               => ( ( Xp @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) )
                  & ( Xq @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) ) ) ) )
         => ( ( Xp @ Xu @ Xv )
            & ( Xq @ Xu @ Xv ) ) ) )) => (! [X: $i,Y: $i] : (((((^ [X:$i,Y:$i] : ((cDOUBLE @ Y @ X) | (cDOUBLE @ (cS @ Y) @ (cS @ X)))) @ X @ Y)) => (((^ [X:$i,Y:$i] : ((cDOUBLE @ Y @ X) | (cDOUBLE @ (cS @ Y) @ (cS @ X)))) @ (cS @ (cS @ X)) @ (cS @ Y)))))))),
    inference(disjunction_elimination,[status(thm)],[])).

thf(half_complete,plain,(( ( ( cDOUBLE @ c0 @ c0 )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xx: $i,Xy: $i] :
          ( ( cDOUBLE @ Xx @ Xy )
         => ( cDOUBLE @ ( cS @ Xx ) @ ( cS @ ( cS @ Xy ) ) ) )
      & ! [Xp: $i > $i > $o,Xq: $i > $i > $o,Xu: $i,Xv: $i] :
          ( ( ( cHALF @ Xu @ Xv )
            & ( Xp @ c0 @ c0 )
            & ( Xq @ c0 @ c0 )
            & ( Xp @ ( cS @ c0 ) @ c0 )
            & ( Xq @ ( cS @ c0 ) @ c0 )
            & ! [Xx: $i,Xy: $i] :
                ( ( ( Xp @ Xx @ Xy )
                  & ( Xq @ Xx @ Xy ) )
               => ( ( Xp @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) )
                  & ( Xq @ ( cS @ ( cS @ Xx ) ) @ ( cS @ Xy ) ) ) ) )
         => ( ( Xp @ Xu @ Xv )
            & ( Xq @ Xu @ Xv ) ) ) )
   => ! [Xu: $i,Xv: $i] :
        ( ( cHALF @ Xu @ Xv )
       => ( ( cDOUBLE @ Xv @ Xu )
          | ( cDOUBLE @ ( cS @ Xv ) @ ( cS @ Xu ) ) ) ) )),
    inference(higher_order_instantiation,[status(thm)],[half_zero,half_one,half_step])).

% SZS output end Proof for SYO336^5
