# bug_hunter_tools

أدوات مساعدة لاختبارات أمنية دفاعية **مصرّح بها فقط**. النسخة التاريخية في هذا المستودع تحتوي ملاحظات وسكربتات تجريبية غير آمنة للتشغيل المباشر؛ راجع `docs/tool-audit.md` قبل استخدامها.

## المسار الآمن الجديد

1. انسخ `scope.example` إلى ملف خارج Git واملأ الهدف الدقيق ومرجع التفويض والنافذة.
2. شغّل فحص المتطلبات دون شبكة:
   ```bash
   scripts/authorized-recon.sh --scope /path/to/scope.env --stage passive
   ```
   الوضع الافتراضي Dry Run ولا يرسل أي طلب.
3. راجع الأوامر المطبوعة والنطاق يدوياً.
4. للتنفيذ منخفض المعدّل بعد التأكد:
   ```bash
   scripts/authorized-recon.sh --scope /path/to/scope.env --stage passive --execute
   ```
5. خزّن الأدلة في مجلد المهمة، ونقّح الأسرار والبيانات الشخصية قبل التقرير.

المراحل المدعومة: `passive` و`web` و`ports`. لا توجد مرحلة استغلال أو brute force أو فحص شامل للمنافذ.

## التحقق المحلي

```bash
bash tests/test-safety.sh
bash -n scripts/authorized-recon.sh scripts/repository-audit.sh
```

المنهجية الكاملة: `METHODOLOGY.md`.

> مهم: أي مفاتيح قديمة ظهرت في تاريخ Git يجب إبطالها وتدويرها؛ حذفها من النسخة الحالية لا يلغي التاريخ.
