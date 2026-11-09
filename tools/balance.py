import math
B=[ # cost, coef, time, rev, mgr
(3.5,1.07,0.5,1,250),
(55,1.15,2.5,50,4000),
(650,1.14,5,450,30000),
(8000,1.13,10,3800,2e5),
(95000,1.12,20,45000,1e6),
(1.15e6,1.11,60,420000,8e6),
(1.4e7,1.10,240,5.2e6,8e7),
(1.7e8,1.09,900,5.5e7,5e8),
(2.0e9,1.08,3600,7.2e8,8e9),
(2.5e10,1.07,14400,1.9e10,1e11)]
MS=[25,50,100,200,300,400]
def ups():
    L=[]
    for tier in range(6):
        base=5e4*1000**(tier*1.0)*(1 if tier==0 else 1)
        for i in range(10): L.append((base*2.4**i, i))
        L.append((base*2.4**10*2,-1))
    return sorted(L)
UP=ups()
def sim(T=3600, pennies=0, clickable=True):
    own=[0]*10; own[0]=1; mgr=[False]*10; mult=[1]*10; gm=1; money=0.0; life=0; t=0; dt=0.5; up_i=0
    log={}
    while t<T:
        bonus=1+0.02*pennies
        inc=0
        for i,(c,k,tm,r,mc) in enumerate(B):
            if own[i]==0: continue
            sp=2**sum(1 for m in MS if own[i]>=m)
            run = mgr[i] or clickable  # player clicks first two
            if run: inc+= r*own[i]*mult[i]*gm*bonus*sp/tm*(1 if mgr[i] else 0.5)
        money+=inc*dt; life+=inc*dt
        # buy loop
        for _ in range(200):
            # simple: prioritize managers & upgrades when affordable, else cheapest business by cost/gain
            done=False
            for i,(c,k,tm,r,mc) in enumerate(B):
                if not mgr[i] and own[i]>0 and mc<=money: money-=mc; mgr[i]=True; done=True
            while up_i<len(UP) and UP[up_i][0]<=money:
                cst,i=UP[up_i]; money-=cst; up_i+=1; done=True
                if i<0: gm*=3
                else: mult[i]*=3
            cand=[]
            for i,(c,k,tm,r,mc) in enumerate(B):
                cost=c*k**own[i]
                sp=2**sum(1 for m in MS if own[i]>=m)
                gain=r*mult[i]*sp/tm*(1 if (mgr[i] or i<=1 or own[i]==0) else 0.3)
                nxt=[m for m in MS if m>own[i]]
                cand.append((cost/max(gain,1e-9)*(0.5 if nxt and nxt[0]-own[i]<=3 else 1),cost,i))
            cand.sort()
            for _,cost,i in cand:
                if cost<=money: money-=cost; own[i]+=1; done=True; break
            if not done: break
        t+=dt
        for m in (60,300,600,1200,1800,2700,3600,5400,7200):
            if abs(t-m)<1e-6: log[m]=(f"{inc:.3g}/s life {life:.3g} own {own} mgr {sum(mgr)} ups {up_i}")
    return log,life
for p in (0,):
    log,life=sim(7200,p)
    for k,v in log.items(): print(k,v)
    for F in (1e9,1e10,1e11):
        print("pennies @F",F,[ (m, int(150*math.sqrt(float(log[m].split('life ')[1].split()[0])/F))) for m in (1800,3600,7200)])
