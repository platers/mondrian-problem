import Geometry
namespace Spread

set_option maxHeartbeats 900000
theorem spiral {U V X : ℕ} (e : U = V + X) (v : 0<V) (x : 0<X) {a b c d : List Box}
    (p : Region ⟨0,0,U,V⟩ a) (q : Region ⟨U,0,V,U⟩ b)
    (r : Region ⟨V,U,U,V⟩ c) (s : Region ⟨0,V,V,U⟩ d) :
    Region ⟨0,0,U+V,U+V⟩ (⟨V,V,X,X⟩ :: (a ++ (b ++ (c ++ d)))) := by
  have z : Box.inside ⟨V,V,X,X⟩ ⟨V,V,X,X⟩ := by simp [Box.inside,x]
  constructor
  · simp only [List.forall_mem_cons,List.forall_mem_append]
    refine ⟨?_,fun t h => inside_trans (p.fit t h) ?_,fun t h => inside_trans (q.fit t h) ?_,
      fun t h => inside_trans (r.fit t h) ?_,fun t h => inside_trans (s.fit t h) ?_⟩
    all_goals simp only [Box.inside,Box.r,Box.t]; omega
  · rw [List.pairwise_cons]
    constructor
    · simp only [List.forall_mem_append]
      refine ⟨fun t h => apart_small ?_ z (p.fit t h),fun t h => apart_small ?_ z (q.fit t h),
        fun t h => apart_small ?_ z (r.fit t h),fun t h => apart_small ?_ z (s.fit t h)⟩
      all_goals simp only [Box.apart,Box.r,Box.t]; omega
    · simp only [List.pairwise_append,List.forall_mem_append,forall_and]
      refine ⟨p.sep,⟨q.sep,⟨r.sep,s.sep,r.apart s ?_⟩,q.apart r ?_,q.apart s ?_⟩,
        p.apart q ?_,p.apart r ?_,p.apart s ?_⟩
      all_goals simp only [Box.apart,Box.r,Box.t]; omega
  · simp only [List.map_cons,List.sum_cons,List.map_append,List.sum_append,
      p.sum,q.sum,r.sum,s.sum,Box.area,e]
    ring
end Spread
