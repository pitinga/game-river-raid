"""Pure trajectory-search policy for synthetic contract tests. No emulator or reference data."""
import collections

MAX_FRAMES = 18000
FRONTIER_LIMIT = 60
ACTIONS = (1,11,12,10,13,0,3,4,2,5)
FOCUS_LIMIT = 24
FOCUS_END = MAX_FRAMES-1
FOCUS_QUOTAS = {4:12, 3:8, 2:4}

def pack(actions):
    out=[]
    for a in actions:
        if out and out[-1][0]==a:
            out[-1][1]+=1
        else:
            out.append([a,1])
    return out

def expand(trace):
    out=[]
    for a,n in trace:
        if type(a) is not int or a not in ACTIONS or type(n) is not int or n<=0 or len(out)+n>MAX_FRAMES:
            raise ValueError("invalid action trace")
        out.extend([a]*n)
    return out

def rank(c):
    return (c["frames"],c["lives"])

def cell_key(c):
    marker=c.get("fuel_marker")
    tail=tuple(expand(c["trace"])[-48::12])
    return (c["lives"],c["frames"]//240,int(marker)//6 if marker is not None else -1,tail)

def trim(cells):
    by_key={}
    for c in cells:
        if c["game_over"] or c["lives"]<=0 or c["frames"]>=MAX_FRAMES:
            continue
        k=cell_key(c)
        if k not in by_key or rank(c)>rank(by_key[k]):
            by_key[k]=c
    pool=list(by_key.values())
    selected={}
    for life in sorted({x["lives"] for x in pool}):
        seen=set()
        for c in sorted((x for x in pool if x["lives"]==life),key=rank,reverse=True):
            bucket=c["frames"]//240
            if bucket not in seen and len(seen)<8:
                selected[cell_key(c)]=c
                seen.add(bucket)
    for c in sorted(pool,key=rank,reverse=True):
        if len(selected)>=FRONTIER_LIMIT:
            break
        selected.setdefault(cell_key(c),c)
    return sorted(selected.values(),key=rank,reverse=True)[:FRONTIER_LIMIT]

def choose_parent(pool,slot,rng,visits=None):
    visits=visits or {}
    def count(c):
        return visits.get(c["screen_sha256"]+str(c["frames"]),0)
    if slot%4==0:
        top=sorted(pool,key=rank,reverse=True)[:8]
        return min(top,key=lambda c:(count(c),-c["frames"]))
    if slot%4==1:
        top=sorted(pool,key=lambda c:(c["lives"],c["frames"]),reverse=True)[:12]
        return min(top,key=lambda c:(count(c),-c["lives"],-c["frames"]))
    if slot%4==2:
        return rng.choice(sorted(pool,key=lambda c:(count(c),-c["lives"],-c["frames"]))[:12])
    return rng.choice(pool)

def flight_quality(survived,elapsed,start_fuel,finish_fuel,hits,fire_frames,brake_frames,forward_frames,weights):
    gain=finish_fuel-start_fuel if start_fuel is not None and finish_fuel is not None else 0
    low=start_fuel is not None and start_fuel<=84
    utility=weights["fuel_weight"]*(2 if low else 1)*gain-weights["fuel_hit_penalty"]*hits
    utility+=(weights["fire_bias"]*fire_frames+weights["forward_bias"]*forward_frames-weights["brake_penalty"]*brake_frames)/max(1,elapsed)
    return (survived,elapsed,utility)

def focus_rank(c):
    # Used only for the early-life training pool, not the global champion.
    return (c["lives"],c["frames"])

def trim_focus(cells):
    by_key={}
    for c in cells:
        if c["game_over"] or c["lives"]<2 or not 600<=c["frames"]<=FOCUS_END:
            continue
        key=(c["lives"],c["frames"]//120,cell_key(c)[-1])
        if key not in by_key or focus_rank(c)>focus_rank(by_key[key]):
            by_key[key]=c
    pool=sorted(by_key.values(),key=focus_rank,reverse=True)
    # Reserve diversity by life count; fill unused reservations by rank.
    eligible=[]
    counts=collections.Counter()
    for c in pool:
        key=(c["lives"],c["frames"]//120)
        if counts[key]<2:
            counts[key]+=1
            eligible.append(c)
    result=[]
    life_counts=collections.Counter()
    for c in eligible:
        group=min(c["lives"],4)
        if life_counts[group]<FOCUS_QUOTAS[group]:
            life_counts[group]+=1
            result.append(c)
    for c in eligible:
        if len(result)>=FOCUS_LIMIT:
            break
        if c not in result:
            result.append(c)
    return sorted(result,key=focus_rank,reverse=True)

def focus_trial(index):
    # 75% of attempts target the early deaths, 25% retain general search.
    return index%4!=3

def focus_parent(pool,anchors,index,rng,visits):
    # Of eight attempts: one early anchor, four high-life continuations,
    # one lower-life continuation, two general attempts.
    if index%8==0 and anchors:
        return anchors[(index//8)%len(anchors)]
    if not pool:
        return rng.choice(anchors)
    highest=max(c["lives"] for c in pool)
    lower=[c for c in pool if c["lives"]<highest]
    if index%8==6 and lower:
        top=sorted(lower,key=rank,reverse=True)[:6]
    else:
        top=sorted((c for c in pool if c["lives"]==highest),key=rank,reverse=True)[:6]
    return min(top,key=lambda c:(visits.get(c["screen_sha256"]+str(c["frames"]),0),
                                 -c["lives"],-c["frames"]))

def general_slot(index):
    # General attempts occur only at index%4==3. Rotate by their own ordinal.
    return index//4

def best_four_frame(cells):
    return max((c["frames"] for c in cells if c["lives"]>=4),default=0)

