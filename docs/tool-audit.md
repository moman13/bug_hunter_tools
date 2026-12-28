# جرد وتقييم الأدوات الفعلية

التقييم مبني على قراءة الكود في commit `a5d5cbe`، لا على أسماء الملفات.

| الملف | الغرض الفعلي | الحالة/الاعتماديات | المخاطر والنواقص |
|---|---|---|---|
| `TBHMv4.sh` | ASN/crawl/JS ثم masscan وbrutespray كدوال | غير مكتمل؛ أدوات ومسارات محلية كثيرة | token ثابت، 65535 منفذاً، معدل 1800، brute force؛ لا يشغّل بأمان |
| `recon/1sub_domin_recon.sh` | subfinder/amass/assetfinder/Gau/DNS APIs ثم httpx | شبكة أدوات كبيرة غير موثقة | API key ثابت، 200 thread، 2500 DNS queries، توسع وactive brute، bug append-to-self |
| `recon/2port_scanner_recon.sh` | masscan كامل ثم nmap service/vuln | masscan+nmap | عالي الضجيج، لا scope filter، لا dedupe للـIP، scan vuln آلي |
| `recon/3github_recon.sh` | اسمه مضلل؛ dirsearch لقائمة أهداف | dirsearch | مكرر، recursion عميق، إشعار بتوكن ثابت |
| `recon/4content_discovery_recon.sh` و`content_discovery.sh` | gobuster/bfac؛ جزء ثانٍ موضوع كسلسلة نصية | غير صالح عملياً ومسارات ثابتة | تكرار، quoting ضعيف، recursion، كتابة مسارات خاصة بهدف قد يكون URL |
| `recon/5endpoint_gathering_recon.sh` | فارغ | لا شيء | لا وظيفة |
| `recon/6js_recon.sh` | gospider/gau/LinkFinder | أدوات خارجية | هدف Gymshark ثابت، `xargs -P500`، تضمين subdomains، لا scope filter |
| `recon/7url_parmeters_recon.sh` | gospider/gau/wayback/hakrawler/ParamSpider | أدوات خارجية | include-subs، مخرجات في cwd، لا dedupe/scope validation |
| `recon/wordlist_generate.sh` | توليد كلمات بحد 20000 | سكربت محلي | وسيطات غير مقتبسة، مسارات ثابتة، لا limits موثقة |
| `dirsearch.sh` | dirsearch لقائمة | dirsearch+wordlist | recursive عميق وheader تضليلي، أسماء output مشتقة من URL |
| `many_dirsearch.sh` | dirsearch لكل سطر | dirsearch | تكرار بلا validation أو rate gate |
| `many_sub_doman.sh` | loop على سكربت غير موجود في المسار | `sub_domin_recon.sh` | غير قابل للتشغيل من بنية المستودع |
| `random_function.sh` | httpx على عدد كبير من المنافذ | httpx | دوال فقط؛ output عالمي؛ توسع منافذ بلا بوابة |
| `recon.sh` | nmap+dirsearch أولي | nmap+dirsearch | syntax/Unicode dash/`mkdir` خاطئة؛ غير قابل للتشغيل |
| `wayback_vlun_gf.sh` | تحليل redirects من Wayback | waybackurls/httpx/gf/anew | 100 thread، لا يستدعي الدالة، لا scope filter |
| `xss.sh` | pipeline محلي للـURLs | uro+parth | ملف input ثابت؛ مرشحات فقط وليست إثبات XSS |
| `helper_command` | ملاحظات SQLi | sqlmap وغيرها | يقترح `--dbs` (استخراج بيانات) بلا بوابة تفويض |
| `helper_command.sh` | دفتر أوامر وأهداف/كوكيز قديمة | غير صالح كسكربت | أهداف خارجية ثابتة، session material، background jobs، خادم HTTP؛ لا يشغّل |
| `main` | قائمة نطاقات قديمة | بيانات فقط | غير موثق التفويض؛ لا تستخدم كـscope |
| `scripts/authorized-recon.sh` | runner جديد Dry Run وبوابة scope | bash + dig/curl/nmap حسب المرحلة | محدود عمداً، لا exploitation، التنفيذ يتطلب acknowledgement |
| `scripts/repository-audit.sh` | فحص محلي syntax/أنماط خطرة | bash+grep | static heuristic؛ لا يثبت صلاحية الهدف أو السر |

## خلاصة الجودة

النسخة التاريخية أقرب لملاحظات شخصية من toolkit قابل للتكرار: لا README أو تثبيت أو version pinning، الاعتماديات والمسارات hard-coded، quoting ضعيف، تكرار واسع، وعدة ملفات لا تعمل. الخطر الأهم هو أسرار/جلسات وأهداف فعلية داخل Git مع أوامر عالية الضجيج. يلزم **تدوير كل المفاتيح التي ظهرت في التاريخ**، ثم تنظيف تاريخ Git في مهمة منفصلة منسقة لأن rewrite يؤثر على جميع النسخ.

المسار الجديد لا يشغّل legacy scripts، ويضيف dry-run وبوابة تفويض ومراحل محدودة واختبارات محلية. تبقى السكربتات القديمة للمرجعية في هذا PR لتجنب تغيير الهدف الأصلي بشكل واسع؛ يجب نقلها إلى `legacy/` أو حذفها تدريجياً بعد مراجعة بشرية.
