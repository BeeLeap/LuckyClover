set +e
echo "==HKID=="; hostname; id | cut -d' ' -f1; echo
echo "==HKIP=="; timeout 8 curl -s -m 8 https://api.ipify.org; echo
T=43.227.71.90
echo "==PORTS=="
for p in 22 2222 22022 22222 2022 1022 22220 11022 5022 32022 8022 10000 10001 43822 50022; do
  timeout 5 bash -c "exec 3<>/dev/tcp/$T/$p" 2>/dev/null && { echo "$p OPEN"; exec 3<&- 3>&-; } || echo "$p closed"
done
echo "==BANNER22=="
timeout 7 bash -c "exec 3<>/dev/tcp/$T/22; timeout 4 head -c 120 <&3" 2>/dev/null | tr -d '\r'; echo
echo "==SSH_AUTH_METHODS=="
for u in root admin; do
  echo "--- user=$u"
  timeout 14 ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PreferredAuthentications=none -o ConnectTimeout=8 -o BatchMode=yes $u@$T 2>&1 | grep -iE "remote protocol version|Authentications that can continue|Permission denied|refused|timed out|No route|banner exchange|Connection closed" | head -4
done
echo "==DONE=="
