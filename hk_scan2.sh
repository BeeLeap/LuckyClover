set +e
T=43.227.71.90
echo "==TOOLS=="; for t in nmap nc masscan python3 ss; do echo -n "$t="; command -v $t || echo none; done
echo "==FULLSCAN=="
if command -v nmap >/dev/null 2>&1; then
  timeout 260 nmap -Pn -p- --min-rate 3000 -T4 --open $T 2>/dev/null | grep -E "^[0-9]+/tcp|Nmap scan|Nmap done"
fi
echo "==PYFULLSCAN=="
timeout 200 python3 - <<'PY'
import asyncio,time
T="43.227.71.90"
async def chk(p,sem,res):
    async with sem:
        try:
            r,w=await asyncio.wait_for(asyncio.open_connection(T,p),timeout=2.5)
            w.close()
            try: await w.wait_closed()
            except: pass
            res.append(p)
        except Exception: pass
async def main():
    sem=asyncio.Semaphore(800)
    res=[]
    tasks=[asyncio.create_task(chk(p,sem,res)) for p in range(1,65536)]
    await asyncio.gather(*tasks)
    print("OPEN:",sorted(res))
asyncio.run(main())
PY
echo "==BANNERS=="
for p in 10000 10001 80 443; do
  echo "--- port $p"
  timeout 6 bash -c "exec 3<>/dev/tcp/$T/$p; timeout 4 head -c 200 <&3" 2>/dev/null | tr -d '\r'; echo
done
echo "==DONE=="
