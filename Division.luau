-- From the game’s Luau lesson renderer. Coordinates use a 964 × 316 stage.
-- Each method returns timed scenes described by colored shapes and captions.
local white,navy,muted,gold,mint,blue,rose,ice="FFFDF5","112A43","A8C7DA","FFD474","86EAC6","9EDAFF","FFAA9B","D6F2FB"
local tile,tile2,green="204361","305975","0E675D"
local function frame(f,title,caption,sec)
    local s={title=title,caption=caption,seconds=sec or math.clamp(1.4+#caption*.055,4.6,7.6),art={}}
    table.insert(f.scenes,s)
    return s.art
end
-- Visible start, offset at entry and optional left-to-right reveal are specified in seconds and pixels.
local function draw(a,x,y,w,h,bg,r,label,size,fg,at,dx,dy,sweep)
    table.insert(a,{x=x,y=y,w=w,h=h,bg=bg,r=r or 0,label=if label~=nil then tostring(label) else nil,
        size=size,fg=fg or white,at=at or 0,dx=dx or 0,dy=dy or 0,sweep=sweep})
end
local function tx(a,s,x,y,w,h,sz,c,t,dx,dy)
    draw(a,x,y,w,h,nil,nil,s,sz,c,t,dx,dy)
end
local function card(a,s,x,y,w,h,c,sz,t,dx,dy)
    draw(a,x,y,w,h,c,math.min(14,h/3),s,sz or 29,navy,t,dx,dy)
end
local function line(a,x,y,w,h,c,t) draw(a,x,y,w,h,c,math.min(4,h/2),nil,nil,nil,t,0,0,true) end
local function tag(a,s,x,y,w,c,t) tx(a,s,x,y,w,30,18,c or muted,t) end
local function smallBox(a,x,y,w,h,bg,t,dx,dy)
    draw(a,x,y,w,h,bg,math.min(6,w*.18),nil,nil,nil,t,dx,dy)
end
local function movie(name) return {name=name,scenes={}} end
local function countText(n,thing) return n.." "..thing..(if n==1 then "" else "s") end
local function multiple(a,b) return a.." × "..b end

local function division(v,why)
    local n,d=v.n,v.d
    local k,left=math.floor(n/d),n%d
    local paper,parts,groups=movie("Long division"),movie("Partial quotients"),movie("Equal shares")
    local digits=tostring(n)
    local records={}
    local carry=0
    for pos=1,#digits do
        local nextDigit=tonumber(digits:sub(pos,pos))
        local before=carry*10+nextDigit
        local take=math.floor(before/d)
        if take>0 or #records>0 then
            local places={"ones","tens","hundreds"}
            table.insert(records,{pos=pos,before=before,take=take,pay=take*d,rest=before%d,prior=carry,digit=nextDigit,place=places[#digits-pos+1]})
        end
        carry=before%d
    end
    local function column(a,upto)
        local function xpos(i) return 151+71*(i-1) end
        local function num(x,endPos,y,sz,c,t,drop)
            local str=tostring(x)
            for i=1,#str do
                tx(a,str:sub(i,i),xpos(endPos-#str+i),y,61,31,sz,c,t,0,drop)
            end
        end
        local current=records[upto]
        local xx=xpos(current.pos)
        draw(a,xx-2,1,65,311,tile,12)
        for i=1,#digits do
            tag(a,({"H","T","O"})[i],xpos(i),0,61,if i==current.pos then gold else muted)
        end
        tx(a,d,62,71,59,38,35,blue)
        line(a,131,65,250,4,ice)
        draw(a,131,65,4,43,ice,2)
        num(n,3,73,32,white)
        for j=1,upto do
            local r=records[j]
            local x=xpos(r.pos)
            local t=if j==upto then .82 else 0
            local y=107+(j-1)*65
            if j>1 then num(r.digit,r.pos,y-32,26,gold,if t>0 then .15 else 0,if t>0 then 105-y else 0) end
            card(a,r.take,x,29,61,33,if r.take==0 then gold else mint,27,t,0,if t>0 then 34 else 0)
            local offset=(#tostring(r.pay)-1)*71
            tx(a,"−",x-offset-39,y,37,29,23,rose,t*1.7)
            num(r.pay,r.pos,y,26,rose,t*1.7)
            line(a,x-offset-34,y+30,offset+97,2,muted,t*1.9)
            num(r.rest,r.pos,y+33,26,mint,t*2.35)
        end
    end
    for i,r in records do
        local zero=r.take==0
        local title=if zero then "Save a place for zero" elseif i==1 then "Start with the biggest place" else "Trade and bring down"
        local words
        if zero then
            words=r.before.." is less than "..d..". Write 0 in the "..r.place.." column. Skipping it would change the value of the other digits."
        elseif i==1 and r.pos==2 then
            words="Trade "..countText(tonumber(digits:sub(1,1)),"hundred").." for tens. Share "..r.before.." tens among "..d.." groups. The "..r.take.." means "..r.take*10 .."."
        elseif i==1 then
            words="Start on the left. Share "..countText(r.before,"hundred").." among "..d.." groups. Each gets "..countText(r.take,"hundred").."."
        elseif r.prior==0 then
            words="Bring down "..r.digit..". Divide "..r.before.." by "..d.." and write "..r.take.." in the "..r.place.." column."
        else
            local big=if r.place=="ones" then "ten" else "hundred"
            words="Trade "..countText(r.prior,big).." for "..r.prior*10 .." "..r.place..". Bring down "..r.digit.." to make "..r.before.." "..r.place.."."
        end
        local a=frame(paper,title,words)
        column(a,i)
        tag(a,string.upper(r.place).." COLUMN",438,11,491,gold)
        if i>1 then tx(a,r.prior.." × 10 + "..r.digit.." = "..r.before,427,53,506,49,31,ice,.1) else tx(a,r.before.." "..r.place.." ÷ "..d,427,53,506,49,32,ice,.1) end
        card(a,multiple(d,r.take).." = "..r.pay,475,117,412,69,if zero then gold else mint,37,.85,0,30)
        tx(a,r.before.." − "..r.pay.." = "..r.rest,427,206,506,58,35,white,1.72)
        tag(a,if i<#records then "Carry "..r.rest.." to the next column" else "Remainder   "..r.rest,420,270,520,ice,2.08)
    end
    -- Subtract friendly multiples down the page. Area widths show each chunk's share.
    local remain=n
    local chunks={}
    while remain>=d do
        local how=math.floor(remain/d)
        local chunk=1
        for _,value in {100,50,40,30,20,10,9,8,7,6,5,4,3,2,1} do
            if value<=how then chunk=value;break end
        end
        table.insert(chunks,chunk)
        local a=frame(parts,if #chunks==1 then "Take a friendly chunk" else "Use what is still left",
            "Try "..countText(chunk,"group").." of "..d..". That takes away "..chunk*d.." from "..remain..", leaving "..remain-chunk*d..".")
        local rest=n
        local subtotal=0
        local list={}
        draw(a,46,56,868,72,tile2,9)
        for i,c in chunks do
            local color=({mint,gold,blue,rose})[i]
            local w=868*(c*d)/n
            local x=46+868*(n-rest)/n
            line(a,x,56,w,72,color,if i==#chunks then .4 else 0)
            if w>57 then tx(a,c*d,x,61,w,62,30,navy,if i==#chunks then .9 else .06) end
            rest-=c*d;subtotal+=c
            table.insert(list,tostring(c))
        end
        tag(a,"WHOLE   "..n,46,8,280,ice)
        tag(a,"LEFT   "..rest,630,8,280,ice,1.2)
        tx(a,remain.." − "..multiple(chunk,d).." = "..rest,54,146,856,65,41,white,1.1,0,15)
        card(a,table.concat(list," + ").."  =  "..countText(subtotal,"group"),131,226,702,65,mint,31,1.75,0,18)
        remain-=chunk*d
    end
    local places={100,10,1}
    local prev=0
    for _,u in places do
        local available=prev*10+math.floor(n/u)%10
        local each=math.floor(available/d)
        local extra=available%d
        if each~=0 or u<=k or u==1 then
            local name=if u==100 then "hundreds" elseif u==10 then "tens" else "ones"
            local single=string.sub(name,1,-2)
            local units=countText(available,single)
            local cap
            if each==0 then
                local tail=if u==10 then "Next, trade any tens left for ones." elseif extra==0 then "Nothing is left over." else "The "..extra.." left over is the remainder."
                cap="Each car gets zero "..name..". Write 0 in the "..name.." column. "..tail
            elseif prev>0 then
                local big=if u==10 then "hundred" else "ten"
                cap="Trade "..countText(prev,big).." for "..prev*10 .." "..name..". Add "..countText(math.floor(n/u)%10,single)..". Share all "..units.." among "..d.." cars."
            else
                cap="Share "..units.." across "..d.." cars. Each gets "..countText(each,single)..". That adds "..each*u.." to each car."
            end
            local a=frame(groups,if each==0 then "Why we write zero" else "Share the "..name,cap)
            tx(a,units.."   ÷   "..d.." cars",16,2,932,46,31,white)
            local w=math.min(176,887/d)
            local x0=482-w*d/2
            for c=1,d do
                local x=x0+w*(c-1)
                draw(a,x+4,70,w-8,109,tile2,10)
                line(a,x+4,179,w-8,8,rose)
                for _,p in {.24,.76} do smallBox(a,x+w*p-8,187,16,16,gold,0) end
                for z=1,each do
                    local xx=x+w/2-33+((z-1)%3)*23
                    local yy=146-math.floor((z-1)/3)*31
                    draw(a,xx,yy,20,25,if u==10 then mint else blue,4,if u>1 then u else nil,12,navy,.12*z+.06*c,482-xx,43-yy)
                end
                if each==0 then tx(a,"0",x,88,w,70,51,gold,1.1,0,-23) end
            end
            tx(a,each.." × "..u.." = "..each*u.." per car",30,219,506,71,31,mint,1.43)
            card(a,extra.." left",569,229,147,57,gold,24,1.75)
            for i=1,extra do smallBox(a,745+(i-1)%4*36,228+math.floor((i-1)/4)*33,26,26,gold,1.3+i*.09,-90,-91) end
        end
        prev=extra
    end
    for _,f in {paper,parts,groups} do
        local s=frame(f,"Check by going backwards",if left>0 then "The remainder must be smaller than "..d..". Multiply the quotient by "..d.." and add "..left..". We are back at "..n.."." else "There is nothing left over. Enter zero after R. Multiply the quotient by "..d.." to get "..n.." back.")
        tag(s,"FULL GROUPS",67,16,338,mint)
        tag(s,"REMAINDER CHECK",551,16,340,gold)
        card(s,multiple(d,k).." = "..(d*k),67,58,338,90,mint,35,.15,0,-13)
        card(s,left.." < "..d,551,58,340,90,gold,39,.58,0,-13)
        tx(s,(d*k).." + "..left.." = "..n,47,165,870,58,39,white,1.22)
        card(s,n.." ÷ "..d.." = "..k.." R "..left,170,237,624,65,blue,34,2.0,0,22)
    end
    if why=="zero" then return {groups,paper,parts} end
    if why=="remainder" then return {parts,groups,paper} end
    return {paper,parts,groups}
end

return division
