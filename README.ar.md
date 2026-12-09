# macOS 27 Golden Gate لـ KDE Plasma 6

[English](README.md) | **العربية**

تحويل كامل ومستقر لبيئة **KDE Plasma 6** إلى مظهر وتجربة **macOS 27 Golden Gate** بأمر تثبيت واحد — بدون كسر الكومبوزيتور وبدون تجميع C++، مع تغطية كاملة لكل أقسام المظهر الـ 10 في إعدادات بلازما + تطبيق إعدادات رسومي (**عربي / إنجليزي**) + سلايدر **Liquid Glass** لكل عنصر + تبديل تلقائي نهاري/ليلي + حماية **OLED** + ثيم **Firefox Safari Glass** + **Global Menu** حقيقي + **Launchpad** و **Spotlight (`Alt+Space`)**.

<p align="center">
  <img src="screenshots/wallpaper-dark.jpg" width="48%" alt="خلفية macOS 27 Golden Gate الداكنة" />
  <img src="screenshots/wallpaper-light.jpg" width="48%" alt="خلفية macOS 27 Golden Gate الفاتحة" />
</p>

---

## التثبيت بأمر واحد

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/elblasy33/macOS-GoldenGate-KDE/main/install.sh)"
```

خيارات إضافية بعد الـ `git clone`:

```bash
git clone https://github.com/elblasy33/macOS-GoldenGate-KDE.git
cd macOS-GoldenGate-KDE
./install.sh               # الوضع الداكن + البار العلوي والـ Dock + SDDM (الافتراضي)
./install.sh --light       # الوضع الفاتح
./install.sh --keep-layout # الحفاظ على البارات الحالية
./install.sh --no-sddm     # تخطي ثيم شاشة الدخول SDDM
./install.sh --no-deps     # تخطي تثبيت حزم النظام
./uninstall.sh             # الإزالة الكاملة واستعادة الإعدادات القديمة
```

---

## المميزات الكاملة
- **الأقسام الـ 10 كاملة في System Settings:** Global Theme، Colors، Kvantum، Plasma Style، Aurorae (أزرار Aqua-Glass وزوايا موحدة)، Icons (بأيقونة سلة الماك 3D)، مؤشرات macOS 27 الأصلية (`macOS27-GoldenGate`)، أصوات النظام (`MacGoldenGate`)، شاشات الإقلاع QML، وشاشة الدخول SDDM Qt6.
- **تطبيق `macOS Golden Gate Settings` (PyQt6 — عربي / إنجليزي):** تحكم منفصل في شفافية النوافذ والقوائم، تباين وتشبع زجاج الـ Dock، قوة الـ Blur وحبيبات الزجاج، القوائم النظيفة، الجدولة التلقائية، حماية OLED، ثيم Firefox، وفحص التحديثات مباشرة من GitHub.
- **Global Menu حقيقي + Launchpad + Spotlight (`Alt+Space`).**
- **ثيم Firefox (Safari Liquid Glass)** مع Backup واستعادة بضغطة واحدة.
- **الترمينال (Konsole + Kitty)** مع عنوان ديناميكي يعرض أيقونة واسم المجلد الحالي.

مرخّص تحت **GPLv3**.
