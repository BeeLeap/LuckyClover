set +e
T=43.227.71.90
echo "==INSTALL_NMAP=="
command -v nmap >/dev/null 2>&1 || { apt-get update -qq >/dev/null 2>&1; DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nmap >/dev/null 2>&1; }
command -v nmap && nmap --version | head -1 || echo "nmap_install_failed"
echo "==NMAP_SYN_FULL=="
timeout 300 nmap -sS -Pn -p- --min-rate 6000 --max-retries 1 -T4 --open $T 2>/dev/null | grep -E "^[0-9]+/tcp|Nmap scan report|Nmap done|Not shown"
echo "==NMAP_TOP_RUN=="
timeout 60 nmap -sS -Pn --top-ports 200 -T4 --open $T 2>/dev/null | grep -E "^[0-9]+/tcp|Nmap done"
echo "==PROBE_10000_10001=="
for p in 10000 10001; do
  echo "--- $p HTTP"
  timeout 8 curl -s -m 6 -i "http://$T:$p/" 2>&1 | head -12
  echo "--- $p TLS"
  timeout 8 bash -c "echo | timeout 5 openssl s_client -connect $T:$p -servername minekuai.cn 2>/dev/null | head -6" 2>/dev/null
  echo "--- $p ssh-client-banner"
  timeout 8 bash -c "printf 'SSH-2.0-probe\r\n' | timeout 5 nc $T $p" 2>/dev/null | head -3 | tr -d '\r'
done
echo "==DONE=="
