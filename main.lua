-- made by not_lowz on dc
-- Recovered source view: the unused packed Luraph payload/decoder block was removed.
-- The reconstructed MODULE dispatcher and its control-flow helpers are retained.
if not buffer then
local _buf={}
local mf=math.floor
local sb=string.byte
local function u8(n) return n%256 end
local function u16(n) return n%65536 end
local function u32(n) return n%4294967296 end
local function s8(n) n=n%256; return n>=128 and n-256 or n end
local function s16(n) n=n%65536; return n>=32768 and n-65536 or n end
local function s32(n) n=n%4294967296; return n>=2147483648 and n-4294967296 or n end
local mfrexp=math.frexp or function(x) if x==0 then return 0,0 end local a=math.abs(x);local e=mf(math.log(a)/math.log(2))+1;return x/2^e,e end
local function f32b(f)
if f~=f then return 0,0,0,0 end
if f==1/0 then return 0,0,128,127 end
if f==-1/0 then return 0,0,128,255 end
if f==0 then return 0,0,0,0 end
local sg=0;if f<0 then sg=1;f=-f end
local m,e=mfrexp(f);e=e+126
if e<=0 then m=mf(m*(2^(e+23))+.5);return m%256,mf(m/256)%256,sg*128,0 end
m=mf((m*2-1)*8388608+.5)
return m%256,mf(m/256)%256,(e%2)*128+mf(m/65536)%128,sg*128+mf(e/2)
end
local function b_f32(b3,b2,b1,b0)
local sg=mf(b0/128);local ex=(b0%128)*2+mf(b1/128);local mn=(b1%128)*65536+b2*256+b3
if ex==0 and mn==0 then return 0 end
if ex==255 then return sg==1 and -1/0 or 1/0 end
if ex==0 then return(sg==1 and -1 or 1)*mn*2^(-149) end
return(sg==1 and -1 or 1)*(1+mn/8388608)*2^(ex-127)
end
local function f64b(f)
if f==0 then return 0,0,0,0,0,0,0,0 end
local sg=0;if f<0 then sg=1;f=-f end
if f==1/0 then return 0,0,0,0,0,0,240,sg*128+127 end
local m,e=mfrexp(f);e=e+1022
local mh=mf((m*2-1)*2^52+.5)
local mlo=mh%(2^32);local mhi=mf(mh/2^32)
return mlo%256,mf(mlo/256)%256,mf(mlo/65536)%256,mf(mlo/16777216)%256,mhi%256,mf(mhi/256)%256,(e%16)*16+mf(mhi/65536)%16,sg*128+mf(e/16)
end
local function b_f64(b7,b6,b5,b4,b3,b2,b1,b0)
local sg=mf(b0/128);local ex=(b0%128)*16+mf(b1/16)
local mhi=(b1%16)*65536+b2*256+b3;local mlo=b4*16777216+b5*65536+b6*256+b7
if ex==0 and mhi==0 and mlo==0 then return 0 end
if ex==2047 then return sg==1 and -1/0 or 1/0 end
local mm=mhi*2^32+mlo
if ex==0 then return(sg==1 and -1 or 1)*mm*2^(-1074) end
return(sg==1 and -1 or 1)*(1+mm*2^(-52))*2^(ex-1023)
end
_buf.create=function(sz) local t={_size=sz,_d={}} for i=0,sz-1 do t._d[i]=0 end return t end
_buf.fromstring=function(s) return{_size=#s,_s=s} end
_buf.tostring=function(b)
if b._s and not b._d then return b._s end
local r={};for i=0,b._size-1 do r[#r+1]=string.char(b._d and b._d[i] or sb(b._s,i+1) or 0) end return table.concat(r)
end
_buf.len=function(b) return b._size end
_buf.fill=function(b,off,val,cnt)
val=u8(val or 0);cnt=cnt or(b._size-off)
if not b._d then local d={};for i=0,b._size-1 do d[i]=sb(b._s,i+1)or 0 end;b._d=d;b._s=nil end
for i=0,cnt-1 do b._d[off+i]=val end
end
local function rd(b,o) if b._s then return sb(b._s,o+1) or 0 end return b._d[o] or 0 end
local function wr(b,o,v)
if b._s then local d={};for i=0,b._size-1 do d[i]=sb(b._s,i+1)or 0 end;b._d=d;b._s=nil end
b._d[o]=v
end
_buf.readu8=function(b,o) return rd(b,o) end
_buf.writeu8=function(b,o,v) wr(b,o,u8(v)) end
_buf.readi8=function(b,o) return s8(rd(b,o)) end
_buf.writei8=function(b,o,v) wr(b,o,u8(v)) end
_buf.readu16=function(b,o)
if b._s then local a,c=sb(b._s,o+1,o+2);return(a or 0)+(c or 0)*256 end
return(b._d[o]or 0)+(b._d[o+1]or 0)*256
end
_buf.writeu16=function(b,o,v) v=u16(v);wr(b,o,v%256);wr(b,o+1,mf(v/256)) end
_buf.readi16=function(b,o) local n=_buf.readu16(b,o);return s16(n) end
_buf.writei16=function(b,o,v) _buf.writeu16(b,o,u16(v)) end
_buf.readu32=function(b,o)
if b._s then local a,c,d,e=sb(b._s,o+1,o+4);return(a or 0)+(c or 0)*256+(d or 0)*65536+(e or 0)*16777216 end
return(b._d[o]or 0)+(b._d[o+1]or 0)*256+(b._d[o+2]or 0)*65536+(b._d[o+3]or 0)*16777216
end
_buf.writeu32=function(b,o,v)
v=u32(v);wr(b,o,v%256);v=mf(v/256);wr(b,o+1,v%256);v=mf(v/256);wr(b,o+2,v%256);wr(b,o+3,mf(v/256)%256)
end
_buf.readi32=function(b,o) return s32(_buf.readu32(b,o)) end
_buf.writei32=function(b,o,v) _buf.writeu32(b,o,u32(v)) end
_buf.readf32=function(b,o)
if b._s then local a,c,d,e=sb(b._s,o+1,o+4);return b_f32(a or 0,c or 0,d or 0,e or 0) end
return b_f32(b._d[o]or 0,b._d[o+1]or 0,b._d[o+2]or 0,b._d[o+3]or 0)
end
_buf.writef32=function(b,o,v) local b3,b2,b1,b0=f32b(v);wr(b,o,b3);wr(b,o+1,b2);wr(b,o+2,b1);wr(b,o+3,b0) end
_buf.readf64=function(b,o)
local function g(i) return rd(b,o+i) end
return b_f64(g(0),g(1),g(2),g(3),g(4),g(5),g(6),g(7))
end
_buf.writef64=function(b,o,v)
local b7,b6,b5,b4,b3,b2,b1,b0=f64b(v)
wr(b,o,b7);wr(b,o+1,b6);wr(b,o+2,b5);wr(b,o+3,b4);wr(b,o+4,b3);wr(b,o+5,b2);wr(b,o+6,b1);wr(b,o+7,b0)
end
_buf.readstring=function(b,o,len)
if b._s then return string.sub(b._s,o+1,o+len) end
local r={};for i=0,len-1 do r[#r+1]=string.char(b._d[o+i]or 0) end return table.concat(r)
end
_buf.writestring=function(b,o,s,len) for i=0,(len or #s)-1 do wr(b,o+i,sb(s,i+1)or 0) end end
_buf.copy=function(d,do_,s,so,len)
if s._s then
local chunk=string.sub(s._s,so+1,so+len)
for i=0,len-1 do wr(d,do_+i,sb(chunk,i+1)or 0) end
else for i=0,len-1 do wr(d,do_+i,s._d[so+i]or 0) end end
end
_buf.readbits=function(b,o,cnt)
local v=rd(b,o)+rd(b,o+1)*256+rd(b,o+2)*65536;return v%(2^cnt)
end
_buf.writebits=function(b,o,cnt,v) end
buffer=_buf
end
if not bit32 then
local mf=math.floor
local function _band(a,b) local r=0;local m=1;while m<=2147483648 do if a%(2*m)>=m and b%(2*m)>=m then r=r+m end;m=m*2 end;return r end
local function _bor(a,b) local r=0;local m=1;while m<=2147483648 do if a%(2*m)>=m or b%(2*m)>=m then r=r+m end;m=m*2 end;return r end
local function _bxor(a,b) local r=0;local m=1;while m<=2147483648 do local x=a%(2*m)>=m;local y=b%(2*m)>=m;if x~=y then r=r+m end;m=m*2 end;return r end
local function _ls(a,n) return mf(a%(2^32)*2^(n%32))%4294967296 end
local function _rs(a,n) return mf(a%(2^32)/2^(n%32)) end
bit32={band=_band,bor=_bor,bxor=_bxor,bnot=function(a) return 4294967295-(a%4294967296) end,
lshift=_ls,rshift=_rs,
arshift=function(a,n) a=a%4294967296;n=n%32;return a>=2147483648 and mf((a-4294967296)/2^n) or mf(a/2^n) end,
lrotate=function(a,n) n=n%32;return _bor(_ls(a,n),_rs(a,32-n)) end,
rrotate=function(a,n) n=n%32;return _bor(_rs(a,n),_ls(a,32-n)) end,
extract=function(n,f,w) w=w or 1;return mf(n%(2^32)/2^f)%(2^w) end,
replace=function(n,v,f,w) w=w or 1;local s=2^f;return n-mf(n/s)%(2^w)*s+(v%(2^w))*s end}
end
if not warn then warn=function(...) print("[W]",...) end end
﻿local FN = {}
local MODULE = {}
function FN.sort_parts_by_size(self, E1, E2, E3)
    return function(E4)
        return function(E5, m1)
            local s1, list = bit32.bxor(97346121, 0), {}
            s1 = FN.loader_step_tk(MODULE, s1 + 510854072)
            for key, value in ipairs(E5) do
                list[#list + 1] = value
            end
            E5 = nil
            E5, s1 = table, FN.loader_step_tk(MODULE, s1 - 204577518)
            E5.sort(list, function(n1, s2)
                return n1.Size.Magnitude > s2.Size.Magnitude
            end)
            E5 = {}
            for index = 1, math.min(m1, #list), 1 do
                E5[index] = list[index]
            end
            return E5
        end
    end
end
MODULE[14014] = FN.sort_parts_by_size
MODULE[26] = assert
function FN.vm_engine_41(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local cell_3 = upvalues[3]
        local up4 = upvalues[4]
        local cell_5 = upvalues[5]
        local cell_6 = upvalues[6]
        local cell_7 = upvalues[7]
        local cell_8 = upvalues[8]
        return function()
            while true do
                local E4 = bit32.bxor(421058650, 0)
                local w2 = cell
                E4 = FN.loader_step_tk(FN.loader_step_ok(MODULE, 3683837569, E4) + FN.loader_step_ok(MODULE, 3683837569, 251744965) + (FN.loader_step_ok(MODULE, 1222259454, (bit32.bor(E4, 251744965))) + FN.loader_step_ok(MODULE, 3683837570, (bit32.bxor(E4, 251744965)))))
                E4 = bit32.bxor(E4, 27605946)
                local n1 = not w2[24]( function()
                    local E5 = cell
                    local cell_4, cell_9, cell_10, cell_11, cell_12, cell_13, a7, o1 = cell, cell, cell, cell, cell, cell, E5[1][cell[2]][cell[3]][cell[4]][cell[5]][cell[6]][cell[7]], cell
                    local T1, z1 = a7[o1[8]](a7), cell
                    local a8, K1, K2 = z1[9]
                    for key, value in a8(T1) do
                        z1 = cell
                        o1, key = cell, value[z1[10]](value, cell[11])
                        E5 = nil
                        if key then
                            local cell_14, T2 = cell
                            T2, E5 = cell, value[cell_14[12]](value, cell[20])
                        else
                            E5 = key
                        end
                        if E5 then
                            local cell_15 = cell
                            local cell_16, o4, cell_17 = cell, value[cell_15[20]][cell[13]], cell
                            local cell_2_2, cell_18, E9 = cell_2, cell, cell_17[16](cell_2, o4[cell[14]](o4, 3))
                            if E9 then
                                cell_3[4][cell_3[6]] = value
                                break
                            end
                        end
                    end
                    a8 = cell_3[4][cell_3[6]]
                    if a8 then
                        local cell_19, cell_20, E8, a9, a10, a11, a12, o2, T2, z2, K3, Z1, u1 = cell, cell, cell_3[4][cell_3[6]][cell[20]][cell[13]]
                        a12, o2, T2, z2, K3, Z1, u1, cell_3[4][cell_3[6]][cell[20]][cell[13]] = cell, cell, cell, cell_2, cell, cell_2, up4, E8[cell[14]](E8, 1, 2) .. cell_2[1][cell[14]](cell_2[1], 1, 10) .. up4 .. cell_5[4][cell_5[6]] .. cell_6[4][cell_6[6]]
                        local E9, E10, s1
                        E10, s1, cell_3[4][cell_3[6]][cell[17]][cell[18]] = cell, cell, cell_7[4][cell_7[6]]
                        local E11, E12, s2
                        E12, s2, cell_3[4][cell_3[6]][cell[20]][cell[19]] = cell, cell, cell_8[4][cell_8[6]]
                    end
                end)
                if n1 then
                    w2 = cell
                    w2[21](cell[22])
                else
                    local cell_21 = cell
                    cell_21[21](cell[23])
                end
            end
        end
    end
end
MODULE[41] = FN.vm_engine_41
function FN.loader_step_fk(self, r1, r2, r3)
    local coroutine_yield = coroutine.yield
    coroutine_yield()
    for key, value in r1, r2, r3 do
        coroutine_yield( true, key, value)
    end
end
MODULE.fk = FN.loader_step_fk
function FN.find_cover_folders(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a, slot_b)
        local up1 = upvalues[1]
        local up2 = upvalues[2]
        return function(E5)
            local now, M1, N1, N2 = os.clock(), not E5
            if M1 then
                E5 = up1
                N2 = now - E5.at < 2
            else
                N2 = M1
            end
            if N2 then
                M1 = up1
                return M1.folders
            end
            E5 = up1
            E5.at = now
            local list = {}
            local l1 = _G and rawget(_G, "__nb_cf") or getgenv and getgenv().__nb_cf or nil
            if l1 then
                local b1 = bit32.bxor(205993756, 0)
                now = nil
                now, b1 = pcall, FN.loader_step_tk(MODULE, b1 + 84326117)
                now( function()
                    for key, value in ipairs(l1:GetRaycastWhitelist()) do
                        if typeof(value) == "Instance" then
                            list[#list + 1] = value
                        end
                    end
                end)
            end
            if #list == 0 then
                now = workspace:FindFirstChild("Arena")
                if now then
                    E5 = {"Barriers", "Extra"}
                    for key_2, value_2 in ipairs(E5) do
                        M1 = now:FindFirstChild(value_2)
                        if M1 then
                            list[#list + 1] = M1
                        end
                    end
                end
            end
            N2 = up1
            N2.folders = list
            M1 = up2
            M1.FilterDescendantsInstances = list
            return list
        end
    end
end
MODULE[14027] = FN.find_cover_folders
function FN.run_bunny_hop(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local cell_3 = upvalues[3]
        local cell_4 = upvalues[4]
        local get_setting = upvalues[5]
        local cell_6 = upvalues[6]
        return function(n4)
            local g1 = false
            cell[4][cell[6]] = g1
            local E2 = not n4.IsSliding
            if E2 then
                pcall(cell_2[4][cell_2[6]], n4)
                return
            end
            E2 = tick()
            local m2, g3 = E2 - cell_3[4][cell_3[6]] < 3
            if m2 then
                local m3, m4, g4
                m4, g4, cell_4[4][cell_4[6]] = get_setting, get_setting, math.min(cell_4[4][cell_4[6]] * (1 + get_setting("BhopGain", 6) / 100), get_setting("BhopMax", 1.6))
            else
                cell_4[4][cell_4[6]] = 1
            end
            cell_3[4][cell_3[6]] = E2
            cell_6[4][cell_6[6]] = cell_6[4][cell_6[6]] + 1
            pcall(n4.HighJump, n4)
        end
    end
end
MODULE[8637] = FN.run_bunny_hop
function FN.apply_icon_spoof(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a)
        local get_setting = upvalues[1]
        local up2 = upvalues[2]
        local up3 = upvalues[3]
        return function()
            local n5 = get_setting
            local icon_pick = n5("IconPick", nil)
            local M1, M2
            if icon_pick then
                n5 = up2
                M2 = n5[icon_pick]
            else
                M2 = icon_pick
            end
            if M2 then
                n5 = up2
                return n5[icon_pick]
            end
            M2 = icon_pick == "Custom"
            if M2 then
                local get_setting_2, m2 = get_setting, tostring(get_setting("IconCustomId", "") or ""):match("%d+")
                return m2 and "rbxassetid://" .. m2 or nil
            end
            n5 = up3
            M2 = n5[icon_pick]
            return M2 and "rbxassetid://" .. M2 or nil
        end
    end
end
MODULE[6882] = FN.apply_icon_spoof
MODULE[118] = buffer.readstring
function FN.send_shoot_input(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a)
        local identity_holder = upvalues[1]
        local fighter_holder = upvalues[2]
        local identity_holder_3 = upvalues[3]
        return function()
            local E6 = bit32.bxor(80979761, 0)
            local M2 = identity_holder
            if not M2.running then
                return
            end
            M2 = identity_holder
            E6 = FN.loader_step_tk(FN.loader_step_ok(MODULE, 74480887, E6) + FN.loader_step_ok(MODULE, 74480887, 117810433) + (FN.loader_step_ok(MODULE, 4220486410, (bit32.bor(E6, 117810433))) + FN.loader_step_ok(MODULE, 4220486408, (bit32.band(E6, 117810433)))))
            local N1 = M2.fighter
            M2 = not N1
            if M2 then
                local g2 = fighter_holder
                if not g2() then
                    return
                end
                g2 = identity_holder
                N1 = g2.fighter
            end
            if not (N1 and N1.EquippedItem) then
                return
            end
            M2 = identity_holder_3
            local s2, g3 = M2.Identity
            if s2 then
                M2 = identity_holder_3
                g3 = M2.Identity.get
            else
                g3 = s2
            end
            s2 = nil
            if g3 then
                M2 = identity_holder_3
                s2 = M2.Identity.get()
            else
                s2 = g3
            end
            M2, g3 = s2 or nil, identity_holder_3
            E6 = bit32.bxor(E6, 491163962)
            local n1, E7 = g3.Identity
            if n1 then
                s2 = identity_holder_3
                E7 = s2.Identity.set
            else
                E7 = n1
            end
            if E7 then
                pcall(identity_holder_3.Identity.set, 2)
            end
            g3, n1 = pcall( function()
                N1:Input("StartShooting")
            end), identity_holder_3
            s2, E7 = n1.Identity
            if s2 then
                n1 = identity_holder_3
                E7 = n1.Identity.set
            else
                E7 = s2
            end
            n1 = E7 and M2
            if n1 then
                pcall(identity_holder_3.Identity.set, M2)
            end
            M2 = not g3
            if M2 then
                E7 = identity_holder
                E7.fighter = nil
            end
        end
    end
end
MODULE[2922] = FN.send_shoot_input
function FN.apply_items(self, E1, E2, E3, E4)
    return function(E5, E6)
        return function(E7, m1)
            local s1 = bit32.bxor(449771448, 0)
            local p1 = not E7
            s1 = FN.loader_step_tk(FN.loader_step_ok(MODULE, 1623243334, s1) + FN.loader_step_ok(MODULE, 1623243334, 291560919) + (FN.loader_step_ok(MODULE, 2671723963, (bit32.bor(s1, 291560919))) + FN.loader_step_ok(MODULE, 2671723961, (bit32.band(s1, 291560919)))))
            if p1 then
                return nil
            end
            local p2, M1
            M1, s1 = pcall, bit32.bxor(s1, 371537316)
            M1( function()
                p2 = E7.Items
            end)
            M1 = type(p2) == "table" and p2[m1] or nil
            return M1
        end
    end
end
MODULE[10394] = FN.apply_items
function FN.apply_rage_bot_void(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a)
        local get_setting = upvalues[1]
        local next_number_holder = upvalues[2]
        return function()
            local get_setting_2 = get_setting
            local s1, get_setting_3 = get_setting_2("RageVoidMin", 150) * 1000000, get_setting
            local n8, E2 = s1 + get_setting_3("RageVoidSpread", 2000) * 1000000
            local next_number_holder_2, next_number_holder_3, next_number_holder_4 = next_number_holder, next_number_holder, next_number_holder
            return Vector3.new(next_number_holder_2:NextNumber(s1, n8), next_number_holder_3:NextNumber(s1, n8), next_number_holder_4:NextNumber(s1, n8))
        end
    end
end
MODULE[8543] = FN.apply_rage_bot_void
function FN.build_text_transparency(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a)
        local alpha_holder = upvalues[1]
        local up2 = upvalues[2]
        return function(E4, text, position, text_color3, text_size, l1)
            local b2 = alpha_holder
            local text_holder = b2(E4, "Text")
            local w1, a1 = E4.gui
            if w1 then
                text_holder.Text = text
                text_holder.TextSize = text_size
                text_holder.TextColor3 = text_color3
                E4 = up2
                text_holder.TextTransparency = 1 - E4.alpha
                text_holder.AnchorPoint = l1 and Vector2.new(0, 0) or Vector2.new(0.5, 0)
                text_holder.TextXAlignment = l1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
                text_holder.Size = UDim2.fromOffset(l1 and 120 or 200, text_size + 2)
                text_holder.Position = UDim2.fromOffset(position.X, position.Y)
                text_holder.ZIndex = 13
            else
                local E5 = bit32.bxor(436417581, 0)
                E5 = FN.loader_step_tk(MODULE, E5 + 131587467)
                text_holder.Text = text
                text_holder.Size = text_size
                text_holder.Center = not l1
                E5 = FN.loader_step_tk(MODULE, E5 + 287287197)
                text_holder.Outline = true
                pcall( function()
                    text_holder.Font = 2
                end)
                text_holder.Color = text_color3
                text_holder.Position = position
                b2 = up2
                text_holder.Transparency = b2.alpha
                text_holder.ZIndex = 3
            end
            text_holder.Visible = true
            return text_holder
        end
    end
end
MODULE[10153] = FN.build_text_transparency
function FN.loader_step_c(self, r1, r2, r3, r4, r5, r6, r7, r8, r9)
    if r8 <= 30 then
        local l2, w1 = r9 - 128, (r1 - 128) * 128
        local E2 = l2 + (r4 * 16384 + w1)
        return 75, 3 + r2, r7, E2
    else
        local E3 = buffer.readu8(r6, 3 + r2)
        local n1, p2, N2, l3 = r7 - 128, 2097152 * (r3 - 128), (r5 - 128) * 128, 16384 * (E3 % 128)
        local s2 = N2 + 2097152 * (E3 - E3 % 128) + (n1 + p2 + l3)
        return 124, r2 + 4, s2, r9
    end
end
MODULE.c = FN.loader_step_c
function FN.apply_material_tint(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a, slot_b)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local up3 = upvalues[3]
        local up4 = upvalues[4]
        return function(material_holder, M1, M2, color, local_transparency_modifier)
            local l2 = cell
            local E3, b1, w1 = l2(material_holder), true
            cell_2[4][cell_2[6]] = b1
            l2 = up3
            local s1 = l2[material_holder]
            local reflectance, material = s1 and Enum.Material.SmoothPlastic
            if reflectance then
                material = reflectance
            else
                l2 = up4
                material = l2(M2.mat)
            end
            reflectance = M2.refl or 0
            if material_holder.Material ~= material then
                material_holder.Material = material
            end
            if material_holder.Color ~= color then
                material_holder.Color = color
            end
            if material_holder.Reflectance ~= reflectance then
                material_holder.Reflectance = reflectance
            end
            if E3.TextureID ~= nil and material_holder.TextureID ~= "" then
                material_holder.TextureID = ""
            end
            if not s1 and material_holder.LocalTransparencyModifier ~= local_transparency_modifier then
                material_holder.LocalTransparencyModifier = local_transparency_modifier
            end
            for key, value in pairs(E3.kids) do
                if value[3] == "tint" then
                    if key.Color3 ~= color then
                        key.Color3 = color
                    end elseif value[3] == "surface" then
                    if key.Parent then
                        key.Parent = nil
                    end
                end
            end
            cell_2[4][cell_2[6]] = false
        end
    end
end
MODULE[6477] = FN.apply_material_tint
function FN.apply_crystal(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local up2 = upvalues[2]
        return function(n6)
            local s2, p1 = cell
            local p2 = up2
            local m1, M1 = s2[p2("XCham" .. n6 .. "Preset", "Crystal")]
            if m1 then
                M1 = m1
            else
                s2 = cell
                M1 = s2.Crystal
            end
            return M1
        end
    end
end
MODULE[8364] = FN.apply_crystal
function FN.fn_12053(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local up3 = upvalues[3]
        local up4 = upvalues[4]
        return function()
            local n5, M1 = 0
            cell[4][cell[6]] = n5
            local n6 = cell_2[4][cell_2[6]]
            if n6 then
                return
            end
            cell_2[4][cell_2[6]] = true
            local pairs_ref, m1 = pairs
            n6 = up3
            for key, value in pairs_ref(n6) do
                key = up4
                key(value)
            end
        end
    end
end
MODULE[12053] = FN.fn_12053
function FN.fn_7638(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        return function()
            local n7 = cell[4][cell[6]] and cell_2[4][cell_2[6]] or nil
            return n7
        end
    end
end
MODULE[7638] = FN.fn_7638
function FN.apply_model(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5, vm_arg6)
    return function(closure_id, upvalues)
        local cell = upvalues[1]
        return function(E7)
            local s2 = cell
            local p1 = s2[E7]
            if p1 then
                local M1 = bit32.bxor(486587262, 0)
                s2 = nil
                s2, M1 = pcall, FN.loader_step_tk(FN.loader_step_ok(MODULE, 123320259, M1) + FN.loader_step_ok(MODULE, 123320259, 524134489) + (FN.loader_step_ok(MODULE, 4048326778, (bit32.bor(M1, 524134489))) + FN.loader_step_ok(MODULE, 123320260, (bit32.bxor(M1, 524134489)))))
                s2( function()
                    p1.model:Destroy()
                end)
            end
            s2 = cell
            s2[E7] = nil
        end
    end
end
MODULE[13722] = FN.apply_model
function FN.apply_find(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a, slot_b)
        local fighter_holder = upvalues[1]
        return function()
            local E6, list, p1 = bit32.bxor(205408413, 0), {}
            p1, E6 = pcall, FN.loader_step_tk(FN.loader_step_ok(MODULE, 563953248, E6) + FN.loader_step_ok(MODULE, 563953248, 311255088) + (FN.loader_step_ok(MODULE, 3731014049, (bit32.bor(E6, 311255088))) + FN.loader_step_ok(MODULE, 3731014047, (bit32.band(E6, 311255088)))))
            p1( function()
                local n2 = fighter_holder
                local E7, p2 = n2.fighter
                if E7 then
                    n2 = fighter_holder
                    p2 = n2.fighter()
                else
                    p2 = E7
                end
                if not p2 then
                    return
                end
                n2 = rawget(p2, "Items")
                if type(n2) == "table" then
                    for key, value in pairs(n2) do
                        list[#list + 1] = value
                    end
                end
                n2 = rawget(p2, "EquippedItem")
                if n2 and not table.find(list, n2) then
                    list[#list + 1] = n2
                end
            end)
            return list
        end
    end
end
MODULE[13112] = FN.apply_find
function FN.apply_bxor(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a, slot_b)
        local cell = upvalues[1]
        return function(E4)
            local s2 = cell
            local p1 = s2[E4]
            if p1 then
                local p2 = bit32.bxor(395358336, 0)
                s2 = nil
                s2, p2 = pcall, FN.loader_step_tk(MODULE, p2 + 295992413)
                s2( function()
                    local cell_2 = cell
                    cell_2[E4]:Destroy()
                end)
                local cell_3 = cell
                cell_3[E4] = nil
            end
        end
    end
end
MODULE[6305] = FN.apply_bxor
function FN.apply_clear(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        return function(E6)
            table.clear(cell)
            local p2 = E6
            cell_2[4][cell_2[6]] = p2
            if not E6 then
                return
            end
            local ipairs_ref, packed = ipairs, table.pack(E6:GetDescendants())
            for key, value in ipairs_ref(FN.loader_step_vk(packed)) do
                key = value:IsA("BasePart")
                if key then
                    local cell_3, cell_4 = cell, cell
                    cell_3[#cell_4 + 1] = value
                end
            end
        end
    end
end
MODULE[18] = FN.apply_clear
function FN.loader_step_146_149(self, r1, offset, r2, r3, r4, r5, r6, r7, bytecode, r8, state, r9)
    if state <= 147 then
        if state <= 146 then
            local T1, z1 = r8 - 128, 128 * (r2 - 128)
            return 9, r5 * 16384 + (T1 + z1), offset + 3, offset, r4, r9, r6, r1, r7
        else
            local N2, T2 = r6 - 128, (r3 - 128) * 128
            local p2 = 16384 * r1 + T2 + N2
            return 65, r8, r2, 3 + offset, r4, r9, p2, r1, r7
        end elseif state <= 148 then
        local p3, N3 = buffer.readu32(bytecode, offset), 4 + offset
        local T3 = p3 / 2
        if not (p3 % 2 == 0) then
            return 29, r8, r2, N3, T3, r9, r6, r1, r7
        else
            return 49, r8, r2, N3, r4, T3, r6, r1, r7
        end elseif state <= 149 then
        local p4 = buffer.readu8(bytecode, offset)
        return p4 < 128 and 130 or 28, r8, r2, offset, r4, r9, r6, p4, r7
    else
        local p5 = buffer.readu8(bytecode, offset)
        return not not (p5 >= 128) and 84 or 121, r8, r2, offset, r4, r9, r6, r1, p5
    end
end
MODULE.q = FN.loader_step_146_149
function FN.find_viewmodel_tool(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local real_names_holder = upvalues[2]
        return function(E6)
            if not E6 then
                return "?"
            end
            local p2 = cell
            local M1, now = p2[E6], os.clock()
            if M1 and now - M1.at < 0.2 then
                return M1.name
            end
            M1 = nil
            p2 = E6.Character
            if p2 and typeof(p2) == "Instance" then
                local first_child_of_class = p2:FindFirstChildOfClass("Tool")
                M1 = (function() if first_child_of_class and first_child_of_class.Name ~= "" then return first_child_of_class.Name else return M1 end end)()
            end
            p2 = not M1
            if p2 then
                local view_models = workspace:FindFirstChild("ViewModels")
                if view_models then
                    local ipairs_ref, packed = ipairs, table.pack(view_models:GetChildren())
                    local g3, w1
                    for key, value in ipairs_ref(FN.loader_step_vk(packed)) do
                        local n1, l2 = value.Name:match("^(.-) %- ([^%-]+)")
                        key = n1 and l2
                        if key then
                            local b2 = n1:lower()
                            local n2, a2 = E6.Name:lower() == b2
                            if n2 then
                                a2 = n2
                            else
                                local real_names_holder_2 = real_names_holder
                                a2 = (real_names_holder_2.realNames[E6] or ""):lower() == b2
                            end
                            if a2 or (E6.DisplayName or ""):lower() == b2 then
                                if g3 then
                                    w1 = nil
                                    break
                                end
                                g3, w1 = value, l2
                            end
                        end
                    end
                    M1 = w1
                end
            end
            M1 = M1 or "?"
            p2 = cell
            p2[E6] = {name = M1, at = now}
            return M1
        end
    end
end
MODULE[11691] = FN.find_viewmodel_tool
MODULE[98] = 2.289883282E9
function FN.apply_glow_alpha(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local glow_alpha_holder = upvalues[1]
        local up2 = upvalues[2]
        local up3 = upvalues[3]
        local up4 = upvalues[4]
        return function(n5, M1, N1, g1, l1, b1, w1, a1, o1, T1)
            local z1 = N1 - M1
            local magnitude = z1.Magnitude
            if magnitude < 0.01 then
                return
            end
            local Z1, u1, W1, W2 = z1 / magnitude, w1 / 2
            if o1 then
                z1 = glow_alpha_holder
                W2 = z1.glow
            else
                W2 = o1
            end
            if W2 then
                o1 = nil
                if a1 then
                    o1 = a1
                else
                    z1 = up2
                    o1 = z1((g1 + l1) / 2)
                end
                magnitude = glow_alpha_holder
                local C3, glow_alpha_holder_2 = w1 + magnitude.glowSize, glow_alpha_holder
                local A1, P1 = w1 + glow_alpha_holder_2.glowSize * 0.5, up3
                P1(n5, M1 - Z1 * C3 / 2, N1 + Z1 * C3 / 2, o1, C3, 0, glow_alpha_holder.glowAlpha * 0.5)
                C3 = up3
                C3(n5, M1 - Z1 * A1 / 2, N1 + Z1 * A1 / 2, o1, A1, 0, glow_alpha_holder.glowAlpha)
            end
            W2 = glow_alpha_holder
            o1 = W2.outline
            if o1 then
                local E2, C4 = up3
                E2(n5, M1 - Z1 * (u1 + 1), N1 + Z1 * (u1 + 1), up4, w1 + 2, 1, T1)
            end
            M1 = M1 - Z1 * u1
            N1 = N1 + Z1 * u1
            if a1 then
                o1 = up3
                o1(n5, M1, N1, a1, w1, 2, T1)
                return
            end
            magnitude = (N1 - M1) / b1
            for index = 1, b1, 1 do
                W2, z1 = M1 + magnitude * (index - 1), up3
                z1(n5, W2, W2 + magnitude, up2(g1 + (l1 - g1) * (index - 0.5) / b1), w1, 2, T1)
            end
        end
    end
end
MODULE[8128] = FN.apply_glow_alpha
function FN.run_full_auto_fire(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues)
        local get_setting = upvalues[1]
        local get_setting_2 = upvalues[2]
        local up3 = upvalues[3]
        local up4 = upvalues[4]
        local cell = upvalues[5]
        local up6 = upvalues[6]
        return function()
            local n7 = get_setting
            local g1, l1, b1 = n7.destroyed
            if g1 then
                l1 = g1
            else
                n7 = get_setting_2
                l1 = not n7("HxFullAuto", false)
            end
            if l1 then
                return
            end
            g1 = up3
            if g1() then
                return
            end
            n7 = up4
            if not n7() then
                return
            end
            g1 = os.clock()
            l1 = g1 - cell[4][cell[6]]
            if l1 < 0.03 then
                return
            end
            l1 = get_setting
            local s3, p1 = l1.fighter
            if s3 then
                n7 = get_setting
                p1 = n7.fighter()
            else
                p1 = s3
            end
            s3 = p1 and p1.EquippedItem
            if not s3 then
                return
            end
            n7 = rawget(s3, "Info")
            l1 = n7 and rawget(n7, "MaxAmmo")
            if type(l1) ~= "number" or l1 <= 0 then
                return
            end
            l1, n7 = rawget(s3, "Name") == "Shotgun"
            if l1 then
                local get_setting_2_2 = get_setting_2
                n7 = (get_setting_2_2("HxInfShotgun", false))
            else
                n7 = l1
            end
            if n7 then
                return
            end
            n7 = rawget(s3, "Data")
            l1 = n7 and rawget(n7, "Ammo")
            if type(l1) == "number" and l1 <= 0 then
                return
            end
            l1 = rawget(s3, "_shoot_cooldown")
            if type(l1) == "number" and l1 < 1000000000 and tick() < l1 then
                return
            end
            n7 = rawget(s3, "_reload_cooldown")
            if type(n7) == "number" and tick() < n7 then
                return
            end
            cell[4][cell[6]] = g1
            g1 = up6
            g1(p1, "StartShooting")
        end
    end
end
MODULE[11622] = FN.run_full_auto_fire
function FN.run_equipped_item(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
    return function(closure_id, upvalues, slot_a, slot_b)
        local fighter_holder = upvalues[1]
        return function()
            local E6 = bit32.bxor(172254638, 0)
            local s1
            s1, E6 = pcall, FN.loader_step_tk(FN.loader_step_ok(MODULE, 1304065954, E6) + FN.loader_step_ok(MODULE, 4294967295, 501184655) + (FN.loader_step_ok(MODULE, 2, (bit32.bor(E6, 501184655))) + (FN.loader_step_ok(MODULE, 2990901341, 4294967295) + FN.loader_step_ok(MODULE, 1304065955, (bit32.bnot(E6))))))
            local n1, E7 = s1( function()
                local s3 = fighter_holder
                local p1, M1 = s3.fighter
                if p1 then
                    s3 = fighter_holder
                    M1 = s3.fighter()
                else
                    M1 = p1
                end
                p1 = M1 and M1.EquippedItem
                return p1 and rawget(p1, "_shoot_cooldown")
            end)
            if not (n1 and type(E7) == "number") or E7 >= 1000000000 then
                return true
            end
            return tick() >= E7
        end
    end
end
MODULE[4241] = FN.run_equipped_item
function FN.loader_step_35_38(self, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, state, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20)
    if state <= 36 then
        if state <= 35 then
            return 63, r20, r18, r3, r2 + 1, r10, r12
        else
            r4[0] = r1
            r11[0] = r6
            r10[0] = r3
            r8[0] = r15
            setmetatable(r4, r18)
            setmetatable(r11, r18)
            setmetatable(r10, r18)
            setmetatable(r8, r18)
            return 89, self[r9](self, r11, r19, r1, r20, nil, r10, r14, r4, r6, r15, r3, r7, r8, r5), r13, r3, r2, r10, r12
        end elseif state <= 37 then
        local n1
        local E2 = r20[5]
        if not (1 == r3) then
            return 117, n1, r18, r3, r2, E2, r12
        else
            return 160, r20, E2, r3, r2, r10, r12
        end elseif state <= 38 then
        return 155, r20, r18, r10 + 128 * (r3 - 128), 2 + r2, r10, r12
    else
        local n2, E3 = r12 - 128, (r16 - 128) * 128
        local p2 = n2 + (r17 * 16384 + E3)
        return 106, r20, r18, r3, r2 + 3, r10, p2
    end
end
MODULE.l = FN.loader_step_35_38
function FN.apply_rage_bot(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a, slot_b, slot_c)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local get_setting = upvalues[3]
        return function(n5)
            local p2, M1 = cell[4][cell[6]]
            if p2 then
                local cframe, cframe_2 = CFrame.new(cell[4][cell[6]].Position), CFrame.Angles(0, cell_2[4][cell_2[6]], 0)
                return cframe * cframe_2
            end
            local get_setting_2, cframe_3, cframe_4 = get_setting, CFrame.new(n5.Position + Vector3.new(0, get_setting("RageHeight", 12), 0)), CFrame.Angles(0, cell_2[4][cell_2[6]], 0)
            return cframe_3 * cframe_4
        end
    end
end
MODULE[14642] = FN.apply_rage_bot
MODULE[50] = setmetatable
function FN.apply_destroyed(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a, slot_b)
        local cell = upvalues[1]
        local destroyed_holder = upvalues[2]
        local up3 = upvalues[3]
        local up4 = upvalues[4]
        local up5 = upvalues[5]
        local up6 = upvalues[6]
        local up7 = upvalues[7]
        return function(n4)
            local l2, b1 = cell[4][cell[6]]
            if l2 then
                b1 = l2
            else
                local destroyed_holder_2 = destroyed_holder
                b1 = destroyed_holder_2.destroyed
            end
            if b1 then
                return
            end
            b1 = up3
            l2 = b1[n4]
            local E6, m1 = not l2
            if E6 then
                m1 = E6
            else
                b1 = up4
                m1 = not b1(l2)
            end
            if m1 then
                return
            end
            E6 = up5
            b1 = E6(l2)
            E6 = up6
            local m4, s2 = E6(l2, b1, 0)
            E6 = up7
            pcall(E6, n4, l2, b1, m4, s2)
        end
    end
end
MODULE[6865] = FN.apply_destroyed
function FN.fn_2748(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local get_attribute_holder = upvalues[1]
        return function()
            local n6 = get_attribute_holder
            local attribute = n6:GetAttribute("EnvironmentID")
            local s1, p1 = attribute == nil
            if s1 then
                n6 = get_attribute_holder
                p1 = n6.Character
            else
                p1 = s1
            end
            if p1 then
                s1 = get_attribute_holder
                attribute = s1.Character:GetAttribute("EnvironmentID")
            end
            return attribute
        end
    end
end
MODULE[2748] = FN.fn_2748
function FN.apply_body(self, n1, n2, n3, n4, n5)
    return function()
        return function(head_holder)
            if not head_holder then
                return
            end
            if head_holder.head then
                head_holder.head.Parent = nil
            end
            if head_holder.body then
                head_holder.body.Parent = nil
            end
        end
    end
end
MODULE[6916] = FN.apply_body
function FN.apply_rage_active(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a, slot_b)
        local rage_active_holder = upvalues[1]
        return function()
            local rage_active_holder_2 = rage_active_holder
            return rage_active_holder_2.rageActive == true
        end
    end
end
MODULE[108] = FN.apply_rage_active
function FN.apply_simulate(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5, vm_arg6)
    return function(closure_id, upvalues)
        local cell = upvalues[1]
        local get_setting = upvalues[2]
        local up3 = upvalues[3]
        return function(...)
            local n8, p1 = cell[4][cell[6]]
            if n8 then
                local get_setting_2 = get_setting
                p1 = (get_setting_2("SimulateSilent", true))
            else
                p1 = n8
            end
            if p1 then
                return
            end
            n8 = up3
            return n8(...)
        end
    end
end
MODULE[5436] = FN.apply_simulate
function FN.loader_step_9_11(self, r1, r2, r3, r4, r5, r6, state, r7, r8, r9, r10, r11)
    if state <= 10 then
        if state <= 9 then
            local T1, new_buffer, K1, Z1 = (r4 + r3) % 256, buffer.create(r9), 16843009 * r4, r9 - r9 % 4
            local w2, u1 = Z1 - 1, 4 + 0
            local W1 = 0 - u1
            return 11, {u1, r5, w2 + 0, W1, nil }, T1, r4, 45, 39, new_buffer, K1, Z1, r11
        else
            return 4, r5, r3, self[62](r2), r8, r10, r7, r1, r6, r11
        end elseif state <= 11 then
        local m2, g2, w3 = r5[4], r5[1], r5[3]
        local T2, z2 = m2 + g2, g2 <= 0
        m2, g2 = T2 >= w3, T2 <= w3
        w3 = z2 and m2 or not z2 and g2
        r5[4] = T2
        if w3 then
            return 30, r5, r3, r4, r8, r10, r7, r1, r6, T2
        else
            return 32, r5, r3, r4, r8, r10, r7, r1, r6, r11
        end
    else
        local m3 = buffer.readu8(r7, 2 + r4)
        return not not (m3 >= 128) and 25 or 31, r5, r3, r4, r8, m3, r7, r1, r6, r11
    end
end
MODULE.gk = FN.loader_step_9_11
function FN.apply_fighter(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5, vm_arg6)
    return function(closure_id, upvalues)
        local up1 = upvalues[1]
        local fighter_holder = upvalues[2]
        return function(n7)
            local s2, p1 = up1
            local E1 = fighter_holder
            local p2, M1 = E1.fighter
            if p2 then
                E1 = fighter_holder
                M1 = E1.fighter()
            else
                M1 = p2
            end
            return s2(M1, n7)
        end
    end
end
MODULE[6449] = FN.apply_fighter
function FN.apply_pack(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5, vm_arg6)
    return function(closure_id, upvalues, slot_a)
        local character_holder = upvalues[1]
        local cell = upvalues[2]
        return function(E7)
            local p2 = character_holder
            local m2 = p2.Character
            local M1, N1 = E7 and m2
            if M1 then
                E7, p2 = ipairs, table.pack(m2:GetChildren())
                for key, value in E7(FN.loader_step_vk(MODULE, p2)) do
                    key = value:IsA("Clothing") or value:IsA("ShirtGraphic")
                    if key then
                        local cell_2 = cell
                        cell_2[value] = m2
                        value.Parent = nil
                    end
                end
            else
                local pairs_ref, cell_3 = pairs, cell
                for key_2, value_2 in pairs_ref(cell_3) do
                    if value_2.Parent then
                        local E9 = bit32.bxor(469319353, 0)
                        local m4
                        m4, E9 = pcall, FN.loader_step_tk(FN.loader_step_ok(MODULE, 1022359950, E9) + FN.loader_step_ok(MODULE, 1022359950, 103892607) + (FN.loader_step_ok(MODULE, 2250247396, (bit32.bor(E9, 103892607))) + FN.loader_step_ok(MODULE, 1022359951, (bit32.bxor(E9, 103892607)))))
                        m4( function()
                            key_2.Parent = value_2
                        end)
                    end
                    local cell_4 = cell
                    cell_4[key_2] = nil
                end
            end
        end
    end
end
MODULE[9515] = FN.apply_pack
function FN.apply_shot_desync_watch(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local shot_desync_watch_holder = upvalues[1]
        return function(E5)
            local s1, pcall_ref = bit32.bxor(75758181, 0), pcall
            s1 = bit32.bxor(s1, 518722971)
            local shot_desync_watch_holder_2 = shot_desync_watch_holder
            local N1 = shot_desync_watch_holder_2.Fire
            s1 = FN.loader_step_tk(FN.loader_step_ok(MODULE, 3628929985, s1) + FN.loader_step_ok(MODULE, 3628929985, 462832139) + (FN.loader_step_ok(MODULE, 666037312, (bit32.bor(s1, 462832139))) + FN.loader_step_ok(MODULE, 666037310, (bit32.band(s1, 462832139)))))
            pcall_ref(N1.step)
            pcall( function()
                local shot_desync_watch_holder_3 = shot_desync_watch_holder
                shot_desync_watch_holder_3.driveRage(E5)
            end)
            pcall(shot_desync_watch_holder.shotDesyncWatch)
        end
    end
end
MODULE[6250] = FN.apply_shot_desync_watch
function FN.apply_table(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        return function(n5, m1)
            local cell_2 = cell
            local color_holder = cell_2[n5]
            if type(color_holder) == "table" and typeof(color_holder.Color) == "Color3" then
                return color_holder.Color
            end
            return m1
        end
    end
end
MODULE[104] = FN.apply_table
function FN.apply_current_camera(self, n1, n2, n3, n4, n5)
    return function()
        return function()
            return workspace.CurrentCamera
        end
    end
end
MODULE[13533] = FN.apply_current_camera
function FN.run_clock(self, vm_arg2, vm_arg3, vm_arg4)
    return function(closure_id, upvalues, slot_a)
        local cell = upvalues[1]
        local cell_2 = upvalues[2]
        local invoke = upvalues[3]
        return function()
            local n6 = cell[4][cell[6]]
            if not n6 then
                return
            end
            n6 = os.clock() - cell_2[4][cell_2[6]] > 0.25
            if n6 then
                local invoke_2 = invoke
                invoke_2()
            end
        end
    end
end
MODULE[10654] = FN.run_clock
function FN.apply_rage_bot_12772(self, vm_arg2, vm_arg3)
    return function(closure_id, upvalues, slot_a)
        local get_setting = upvalues[1]
        local fighter_controller_holder = upvalues[2]
        local up3 = upvalues[3]
        return function()
            local E4, list, N1 = bit32.bxor(191929840, 0), {}
            local N2, g1 = get_setting
            g1, E4 = not N2("RageMeleeSafe", true), bit32.bxor(E4, 65313468)
            E4 = FN.loader_step_tk(FN.loader_step_ok(MODULE, 1392283174, E4) + FN.loader_step_ok(MODULE, 1392283174, 339204296) + (FN.loader_step_ok(MODULE, 1510400948, (bit32.bor(E4, 339204296))) + FN.loader_step_ok(MODULE, 1392283175, (bit32.bxor(E4, 339204296)))))
            if g1 then
                return list
            end
            local n1, E5
            pcall( function()
                local E6 = fighter_controller_holder
                local l1, b1 = E6.fighterController
                if l1 then
                    E6 = fighter_controller_holder
                    b1 = E6.fighterController()
                else
                    b1 = l1
                end
                n1 = b1 and rawget(b1, "_player_to_fighter")
            end)
            N2, g1 = ipairs, fighter_controller_holder
            local E6 = g1.playerList or {}
            for key, value in N2(E6) do
