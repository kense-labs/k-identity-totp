---- MODULE Contract ----
\* sync: 39864da252e74c2da6c4ac0a70ab34ef4607f32c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@39864da
\* anchor accepted: verification/model.k:5@39864da
\* anchor post: verification/model.k:5@39864da
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,5,6,9,10,11}
Observed == {1,5,6,9,10,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@39864da
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
