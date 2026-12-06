"""Evenly yeni arayüz metinleri (ev.*). tr-TR ve en-US'e yazar; de-DE ve es-ES
için yeni özelliklerde İngilizce kopya kullanılır (Mind çevirilerine dokunulmaz).

Çalıştırma: python -X utf8 tool/content/evenly_strings.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TR_DIR = os.path.join(ROOT, "assets", "translations")

# anahtar: (tr, en)
S = {
    "brand.tagline": ("Sadece egzersiz yapma. Daha iyi hareket et.", "Don't just exercise. Move better."),
    "brand.sub": ("Bir fizyoterapistin tasarladığı akıllı hareket koçun.", "Your intelligent movement coach, designed by a physiotherapist."),
    "nav.today": ("Bugün", "Today"), "nav.body": ("Body", "Body"), "nav.coach": ("AI Koç", "AI Coach"),
    "nav.mind": ("Mind", "Mind"), "nav.progress": ("İlerleme", "Progress"), "nav.profile": ("Profil", "Profile"),
    "mind.flow": ("Akış", "Flow"), "mind.library": ("Kütüphane", "Library"),
    "common.all": ("Tümü", "All"), "common.allCategories": ("Tüm kategoriler", "All categories"),
    "common.allGoals": ("Tüm hedefler", "All goals"), "common.back": ("Geri", "Back"), "common.cancel": ("Vazgeç", "Cancel"),
    "common.continue": ("Devam", "Continue"), "common.loadError": ("İçerik yüklenemedi. Uygulamayı yeniden başlatmayı dene.", "Content could not be loaded. Try restarting the app."),
    "common.close": ("Kapat", "Close"), "common.save": ("Kaydet", "Save"),
    # hedefler
    "goal.loseWeight": ("Kilo vermek", "Lose weight"), "goal.buildMuscle": ("Kas geliştirmek", "Build muscle"),
    "goal.posture": ("Daha iyi duruş", "Better posture"), "goal.flexibility": ("Esneklik", "Flexibility"),
    "goal.conditioning": ("Kondisyon", "Conditioning"), "goal.balance": ("Denge", "Balance"),
    "goalHint.loseWeight": ("Daha aktif bir rutinle kilo verme hedefini destekle", "Support your weight-loss goal with a more active routine"),
    "goalHint.buildMuscle": ("Vücut ağırlığı ve basit ekipmanla güçlen", "Get stronger with bodyweight and simple equipment"),
    "goalHint.posture": ("Boyun, omuz ve sırt için hareket", "Movement for neck, shoulders and back"),
    "goalHint.flexibility": ("Daha rahat ve geniş hareket açıklığı", "Move more freely through a wider range"),
    "goalHint.conditioning": ("Dayanıklılığını ve enerjini artır", "Build endurance and energy"),
    "goalHint.balance": ("Günlük hayatta daha sağlam adımlar", "Steadier steps in daily life"),
    # kategoriler
    "cat.cardio": ("Kardiyo", "Cardio"), "cat.strength": ("Kuvvet", "Strength"), "cat.mobility": ("Mobilite", "Mobility"),
    "cat.flexibility": ("Esneklik", "Flexibility"), "cat.balance": ("Denge", "Balance"),
    "cat.functional": ("Fonksiyonel", "Functional"), "cat.breathing": ("Nefes", "Breathing"),
    "eq.none": ("Ekipman yok", "No equipment"), "eq.mat": ("Mat", "Mat"), "eq.chair": ("Sandalye", "Chair"),
    "eq.wall": ("Duvar", "Wall"), "eq.dumbbell": ("Dambıl", "Dumbbells"), "eq.band": ("Direnç bandı", "Resistance band"),
    "pref.noJumping": ("Zıplama olmasın", "No jumping"), "pref.noFloor": ("Yere inmeyeyim", "No floor work"),
    "pref.quiet": ("Sessiz olsun", "Keep it quiet"), "pref.kneeFriendly": ("Dizlerime nazik", "Gentle on knees"),
    "pref.backFriendly": ("Belime nazik", "Gentle on lower back"),
    "prefHint.noJumping": ("Zıplamalı hareketlerin yerine düşük etkili seçenekler", "Low-impact options instead of jumps"),
    "prefHint.noFloor": ("Yere yatma ya da diz çökme yerine ayakta veya sandalyede", "Standing or chair options instead of floor work"),
    "prefHint.quiet": ("Apartman dostu, ses çıkarmayan hareketler", "Apartment-friendly, quiet moves"),
    "prefHint.kneeFriendly": ("Derin diz bükme ve lunge yerine alternatifler", "Alternatives to deep knee bends and lunges"),
    "prefHint.backFriendly": ("Bel bölgesini zorlayabilecek hareketlere alternatifler", "Alternatives to moves that load the lower back"),
    "exp.newcomer": ("Yeni başlıyorum", "I'm new to this"), "exp.returning": ("Ara verdim, geri dönüyorum", "I'm getting back into it"),
    "exp.regular": ("Düzenli egzersiz yapıyorum", "I exercise regularly"),
    "expHint.newcomer": ("Temel hareketlerle, kısa seanslarla başlarız", "We'll start with basics and short sessions"),
    "expHint.returning": ("Tanıdık hareketlerle yeniden ritim kurarız", "We'll rebuild your rhythm with familiar moves"),
    "expHint.regular": ("Daha tempolu ve zorlayıcı planlar önerebiliriz", "We can suggest faster, more demanding plans"),
    "pos.standing": ("Ayakta", "Standing"), "pos.seated": ("Oturarak", "Seated"), "pos.floor": ("Yerde", "Floor"), "pos.wall": ("Duvarda", "Wall"),
    "level.1": ("Başlangıç", "Beginner"), "level.2": ("Orta", "Intermediate"), "level.3": ("İleri", "Advanced"),
    "camera.none": ("Kamerasız", "No camera"), "camera.inDevelopment": ("Geliştiriliyor", "In development"),
    "camera.beta": ("Beta · doğrulanmadı", "Beta · not validated"), "camera.validated": ("Kamera koçu", "Camera coach"),
    "camera.betaShort": ("Beta", "Beta"), "camera.androidOnly": ("Beta · şimdilik Android", "Beta · Android for now"),
    "camera.betaDesc": ("Bu hareketi kameranla deneyebilirsin. Değerlendirme henüz doğrulama testlerinden geçmedi; sonuçları kesin kabul etme.",
                        "You can try this move with your camera. The analysis hasn't passed validation tests yet, so don't treat results as definitive."),
    "camera.betaPlatform": ("Bu hareketin kamera denemesi şu an yalnızca Android'de var.", "The camera trial for this move is Android-only for now."),
    "camera.devDesc": ("Kamera koçluğu bu hareket için geliştiriliyor. Doğruluk ölçütlerini geçene kadar açılmayacak.",
                       "Camera coaching for this move is in development. It won't be enabled until it meets our accuracy criteria."),
    "camera.validatedDesc": ("Kamera koçu bu harekette doğruluk ölçütlerimizi geçti.", "The camera coach met our accuracy criteria for this move."),
    "area.ankles": ("Ayak bileği", "Ankles"), "area.arms": ("Kollar", "Arms"), "area.back": ("Sırt", "Back"), "area.breath": ("Nefes", "Breath"),
    "area.calves": ("Baldır", "Calves"), "area.chest": ("Göğüs", "Chest"), "area.core": ("Gövde merkezi", "Core"),
    "area.forearms": ("Önkol", "Forearms"), "area.full_body": ("Tüm vücut", "Full body"), "area.glutes": ("Kalça kasları", "Glutes"),
    "area.grip": ("Kavrama", "Grip"), "area.hamstrings": ("Arka bacak", "Hamstrings"), "area.hips": ("Kalça", "Hips"),
    "area.inner_thigh": ("İç bacak", "Inner thigh"), "area.legs": ("Bacaklar", "Legs"), "area.lower_back": ("Bel", "Lower back"),
    "area.neck": ("Boyun", "Neck"), "area.obliques": ("Yan karın", "Obliques"), "area.pelvis": ("Pelvis", "Pelvis"),
    "area.quads": ("Ön bacak", "Quads"), "area.shoulders": ("Omuzlar", "Shoulders"), "area.sides": ("Gövde yanları", "Sides"),
    "area.spine": ("Omurga", "Spine"), "area.upper_back": ("Üst sırt", "Upper back"), "area.wrists": ("El bileği", "Wrists"),
    "unit.reps": ("{} tekrar", "{} reps"), "unit.sec": ("{} sn", "{} sec"), "unit.perSide": ("her taraf {}", "{} per side"),
    "unit.min": ("{} dk", "{} min"), "unit.weeks": ("{} hafta", "{} weeks"), "unit.moves": ("{} hareket", "{} moves"),
    "media.placeholder": ("Geçici görsel", "Placeholder"),
    "tag.free": ("Ücretsiz", "Free"), "tag.freeStart": ("Ücretsiz başla", "Start free"), "tag.premium": ("Premium", "Premium"),
    # body
    "body.title": ("Daha iyi hareket et", "Move better"), "body.byGoal": ("Hedefine göre programlar", "Programs by goal"),
    "body.quick": ("Kısa seanslar", "Short sessions"), "body.categories": ("Hareket türleri", "Movement types"),
    "body.allExercises": ("Tümü ({})", "All ({})"), "body.noPrograms": ("Bu hedef için program yok.", "No programs for this goal."),
    "body.weightNote": ("Kilo değişimi beslenme, uyku ve günlük hareket gibi birçok etkene bağlıdır; Evenly belirli bir sonuç garanti etmez.",
                        "Weight change depends on many factors like nutrition, sleep and daily activity; Evenly doesn't guarantee a specific result."),
    "body.regions": ("Bölgeye göre", "By body area"),
    "lib.title": ("Hareket kütüphanesi", "Movement library"), "lib.search": ("Hareket ara", "Search moves"),
    "lib.noEquipment": ("Ekipmansız", "No equipment"), "lib.cameraOnly": ("Kamera koçlu", "Camera coach"),
    "lib.count": ("{} hareket", "{} moves"), "lib.empty": ("Bu filtrelerle hareket bulunamadı.", "No moves match these filters."),
    # hareket detayı
    "ex.try": ("Hareketi dene", "Try this move"), "ex.how": ("Nasıl yapılır", "How to do it"), "ex.cue": ("Koçun ipucu", "Coach cue"),
    "ex.feel": ("Nerede hissetmelisin", "Where you should feel it"), "ex.mistakes": ("Sık yapılan hatalar", "Common mistakes"),
    "ex.physio": ("Fizyoterapist notu", "Physio note"), "ex.variations": ("Varyasyonlar", "Variations"),
    "ex.easier": ("Daha kolay versiyon", "Easier version"), "ex.harder": ("Daha zor versiyon", "Harder version"),
    "ex.highImpact": ("Zıplamalı", "High impact"),
    "ex.safety": ("Ağrı, göğüs ağrısı, baş dönmesi ya da nefes darlığı hissedersen egzersizi bırak. Evenly tıbbi tavsiye vermez.",
                  "Stop if you feel pain, chest pain, dizziness or shortness of breath. Evenly does not provide medical advice."),
    "ex.draft": ("Geliştirici notu: içerik taslak, fizyoterapist incelemesi bekliyor.", "Developer note: draft content awaiting physio review."),
    "ex.muscles": ("Çalışan bölgeler", "Areas worked"), "ex.history": ("Kamera geçmişi", "Camera history"),
    # plan
    "plan.plan": ("Program", "Program"), "plan.single": ("Kısa seans", "Short session"), "plan.active": ("Aktif programın", "Your active program"),
    "plan.finished": ("Programı tamamladın. Tebrikler!", "You've completed the program. Well done!"),
    "plan.weekSession": ("Hafta {} / {} · {}", "Week {} of {} · {}"), "plan.weekSessionShort": ("HAFTA {} · SEANS {}", "WEEK {} · SESSION {}"),
    "plan.sessionsDone": ("{} / {} seans tamamlandı", "{} of {} sessions done"), "plan.repeat": ("Son seansı tekrarla", "Repeat last session"),
    "plan.startNext": ("Sıradaki seansı başlat", "Start next session"), "plan.startPlan": ("Programa başla", "Start program"),
    "plan.startSession": ("{}. seansı başlat", "Start session {}"), "plan.unlock": ("Premium ile aç", "Unlock with Premium"),
    "plan.weeksLabel": ("hafta", "weeks"), "plan.sessionLabel": ("seans", "session"), "plan.perWeek": ("haftada", "per week"),
    "plan.perWeekN": ("haftada {}", "{}× a week"), "plan.minutes": ("dakika", "minutes"), "plan.level": ("seviye", "level"),
    "plan.freeWeeks": ("İlk {} hafta ücretsiz", "First {} weeks free"), "plan.nextSession": ("{}. seans", "Session {}"),
    "plan.content": ("İçerik", "Content"), "plan.adaptedFrom": ("{} yerine, tercihine göre", "Instead of {}, based on your preferences"),
    "plan.adaptedCount": ("Tercihlerine ve ekipmanına göre {} hareket uyarlandı.", "{} moves adapted to your preferences and equipment."),
    "plan.removedCount": ("{} hareket uygun alternatifi olmadığı için çıkarıldı.", "{} moves removed because no suitable alternative exists."),
    "plan.rotation": ("Seans döngüsü", "Session rotation"),
    "plan.rotationDesc": ("Program {} farklı seans arasında döner; her hafta yoğunluk biraz artar.", "The program rotates between {} sessions; intensity rises a little each week."),
    "plan.weeklyPlan": ("Haftalık plan", "Weekly plan"), "plan.week": ("{}. hafta", "Week {}"),
    "plan.leave": ("Programı bırak", "Leave program"), "plan.switchTo": ("Bu programa geç", "Switch to this program"),
    "block.warmup": ("Isınma", "Warm-up"), "block.main": ("Ana bölüm", "Main"), "block.cooldown": ("Soğuma", "Cool-down"),
    "length.short": ("Kısa", "Short"), "length.standard": ("Standart", "Standard"), "length.long": ("Uzun", "Long"),
    # oynatıcı
    "player.start": ("Seansı başlat", "Start session"), "player.intensity": ("Yoğunluk %{}", "Intensity {}%"),
    "player.getReady": ("Hazır ol", "Get ready"), "player.rest": ("Dinlen", "Rest"), "player.switchSide": ("Taraf değiştir", "Switch sides"),
    "player.next": ("Sıradaki", "Up next"), "player.setOf": ("Set {} / {}", "Set {} of {}"), "player.side": ("{}. taraf", "Side {}"),
    "player.pause": ("Duraklat", "Pause"), "player.paused": ("Duraklatıldı", "Paused"), "player.resume": ("Devam et", "Resume"),
    "player.easier": ("Kolaylaştır: {}", "Make it easier: {}"), "player.skipExercise": ("Bu hareketi atla", "Skip this move"),
    "player.end": ("Seansı bitir", "End session"), "player.stopIfPain": ("Ağrı ya da baş dönmesi hissedersen dur.", "Stop if you feel pain or dizziness."),
    "player.plus15": ("+15 sn", "+15 sec"), "player.doneSet": ("Bitti", "Done"), "player.skip": ("Atla", "Skip"),
    "player.startNow": ("Şimdi başla", "Start now"), "player.voice": ("Sesli rehber", "Voice guide"),
    "player.tempoNote": ("Tempo sayacı · {} sn/tekrar · kamera saymıyor", "Tempo counter · {} s/rep · not camera-counted"),
    "voice.getReady": ("Hazırlan. {}", "Get ready. {}"), "voice.go": ("Başla", "Go"), "voice.goReps": ("Başla. {} tekrar", "Go. {} reps"),
    "voice.restSet": ("Dinlen", "Rest"), "voice.restNext": ("Dinlen. Sıradaki: {}", "Rest. Up next: {}"),
    "voice.switchSide": ("Taraf değiştir", "Switch sides"), "voice.done": ("Harika iş. Seans bitti.", "Great work. Session complete."),
    # özet
    "summary.title": ("Seans tamamlandı", "Session complete"), "summary.shortTitle": ("Seans sona erdi", "Session ended"),
    "summary.moves": ("hareket", "moves"), "summary.easier": ("kolaylaştırma", "made easier"), "summary.done": ("Bitir", "Finish"),
    "summary.how": ("Nasıl geçti?", "How did it feel?"),
    "summary.howSub": ("Cevabına göre sonraki seansın yoğunluğunu ayarlarız.", "We'll adjust your next session based on your answer."),
    "summary.notRecorded": ("Seans çok kısa olduğu için geçmişe kaydedilmedi.", "This session was too short to be saved to your history."),
    "summary.repSources": ("Tekrar kaynakları", "Rep sources"),
    "effort.easy": ("Kolaydı", "Easy"), "effort.right": ("Tam kıvamında", "Just right"), "effort.hard": ("Zordu", "Hard"),
    "effortResult.easy": ("Sonraki seans biraz daha zorlayıcı olacak.", "Your next session will be a little more challenging."),
    "effortResult.right": ("Aynı yoğunlukta devam ediyoruz.", "We'll keep the same intensity."),
    "effortResult.hard": ("Sonraki seansı biraz hafifleteceğiz.", "We'll make your next session a little lighter."),
    # onboarding
    "onb.meetTitle": ("Koçunla tanış", "Meet your coach"), "onb.meetSub": ("2 dakikada planını kişiselleştir", "Personalize your plan in 2 minutes"),
    "onb.start": ("Başlayalım", "Let's start"), "onb.understood": ("Anladım", "Got it"),
    "onb.hello": ("Merhaba, ben Evenly.", "Hi, I'm Evenly."),
    "onb.helloSub": ("Bir fizyoterapistin tasarladığı hareket koçunum. Seni biraz tanıyalım, sana uygun bir başlangıç hazırlayalım.",
                     "I'm a movement coach designed by a physiotherapist. Let's get to know you and build the right start."),
    "onb.point1": ("Hedefine ve zamanına göre plan", "A plan built around your goal and time"),
    "onb.point2": ("Tercihlerine göre uyarlanan hareketler", "Moves adapted to your preferences"),
    "onb.point3": ("Kameranla form koçluğu (beta)", "Form coaching with your camera (beta)"),
    "onb.time": ("Sağlık soruları sormuyoruz. Yaklaşık 2 dakika sürer.", "No health questionnaire. Takes about 2 minutes."),
    "onb.goalsTitle": ("Seni buraya ne getirdi?", "What brings you here?"),
    "onb.goalsSub": ("En fazla 3 hedef seç; sıralama önceliğini belirler.", "Pick up to 3 goals; the order sets priority."),
    "onb.expTitle": ("Egzersiz deneyimin nasıl?", "How's your exercise experience?"),
    "onb.activeTitle": ("Şu an haftada kaç gün hareket ediyorsun?", "How many days a week do you move now?"),
    "onb.active0": ("Neredeyse hiç", "Rarely"), "onb.active1": ("1–2 gün", "1–2 days"), "onb.active3": ("3 gün ve üstü", "3+ days"),
    "onb.timeTitle": ("Günde ne kadar zaman ayırabilirsin?", "How much time can you give each day?"),
    "onb.timeSub": ("Seans süresini buna göre ayarlarız; her zaman değiştirebilirsin.", "We'll size your sessions to this; you can change it anytime."),
    "onb.daysTitle": ("Haftada kaç gün?", "How many days a week?"), "onb.daysN": ("{} gün", "{} days"),
    "onb.daysHint": ("Haftada 2–3 gün kuvvet çalışması çoğu yetişkin için iyi bir başlangıçtır.", "Two to three strength days a week is a good start for most adults."),
    "onb.eqTitle": ("Elinde neler var?", "What do you have?"),
    "onb.eqSub": ("Duvar ve zemin her evde var sayılır.", "We assume every home has a wall and floor."),
    "onb.prefTitle": ("Hareket tercihlerin", "Your movement preferences"),
    "onb.prefSub": ("İsteğe bağlı. Seçtiklerine göre hareketleri uyarlarız.", "Optional. We'll adapt moves to what you choose."),
    "onb.safetyTitle": ("Kısa bir güvenlik notu", "A quick safety note"),
    "onb.safety1": ("Ağrı, göğüs ağrısı, baş dönmesi ya da olağandışı nefes darlığı hissedersen hemen dur.",
                    "Stop right away if you feel pain, chest pain, dizziness or unusual shortness of breath."),
    "onb.safety2": ("Bir sağlık durumun, yakın zamanda geçirdiğin bir ameliyat ya da hamilelik varsa önce sağlık profesyoneline danış.",
                    "If you have a health condition, recent surgery or are pregnant, check with a health professional first."),
    "onb.safety3": ("Evenly tıbbi tavsiye vermez ve tedavi yerine geçmez.", "Evenly does not give medical advice and is not a treatment."),
    "onb.readyTitle": ("Planın hazır", "Your plan is ready"),
    "onb.readySub": ("Cevaplarına göre önerimiz bu. İstediğin zaman değiştirebilirsin.", "Here's our suggestion based on your answers. Change it anytime."),
    "onb.recommended": ("Senin için önerilen", "Recommended for you"),
    "onb.adaptsNote": ("Hareketler ekipmanına ve tercihlerine göre uyarlanacak.", "Moves will be adapted to your equipment and preferences."),
    "onb.firstSession": ("İlk seansımı başlat", "Start my first session"), "onb.later": ("Önce programlara bakayım", "Let me browse first"),
    # bugün
    "today.morning": ("Günaydın", "Good morning"), "today.afternoon": ("İyi günler", "Good afternoon"),
    "today.evening": ("İyi akşamlar", "Good evening"), "today.night": ("İyi geceler", "Good night"),
    "today.weekGoal": ("Bu hafta {} / {} seans", "{} of {} sessions this week"), "today.goalMet": ("Hedef tamam", "Goal met"),
    "today.meetBody": ("Hedefini, zamanını ve tercihlerini öğrenelim; sana uygun ilk seansı hazırlayalım.",
                       "Tell us your goal, time and preferences, and we'll prepare your first session."),
    "today.suggested": ("Senin için önerilen", "Suggested for you"), "today.quick": ("Kısa molalar", "Quick breaks"),
    "today.coachTitle": ("Kameralı koçluk", "Camera coaching"),
    "today.coachSub": ("Formunu kameranla kontrol et · {} ücretsiz deneme", "Check your form with your camera · {} free trials"),
    "today.coachSubNone": ("Kamera koçluğu bu cihaz için geliştiriliyor.", "Camera coaching is being developed for this device."),
    "today.mindTitle": ("Nefes ve rahatlama", "Breath and relaxation"),
    "today.mindSub": ("Nefes egzersizleri, sesler ve uyku", "Breathing, sounds and sleep"),
    "today.focusTitle": ("Bugünün odağı", "Today's focus"),
    # ilerleme
    "progress.title": ("Gelişimin", "Your progress"), "progress.sessions": ("seans", "sessions"),
    "progress.minutes": ("dakika hareket", "minutes moved"), "progress.streak": ("hafta üst üste", "weeks in a row"),
    "progress.history": ("Seans geçmişi", "Session history"),
    "progress.empty": ("Henüz seans yok. İlk seansından sonra gelişimin burada görünecek.", "No sessions yet. Your progress will appear here after your first session."),
    "progress.goBody": ("Bir seans seç", "Pick a session"), "progress.coachHistory": ("Kamera seansları", "Camera sessions"),
    # koç
    "coach.name": ("AI Hareket Koçu", "AI Movement Coach"),
    "coach.heroTitle": ("Formunu gerçek zamanlı kontrol et", "Check your form in real time"),
    "coach.heroBody": ("Telefonunun kamerası hareketini cihazında izler; açıklığı ölçer, tekrarları sayar ve anlık ipuçları verir. Şu an beta aşamasında.",
                       "Your phone's camera follows your movement on-device; it measures range, counts reps and gives live cues. Currently in beta."),
    "coach.tryWith": ("Dene: {}", "Try: {}"), "coach.tryShort": ("Kamerayla dene", "Try with camera"),
    "coach.trialsLeft": ("{} ücretsiz deneme hakkın var", "You have {} free trials left"),
    "coach.premiumUnlimited": ("Premium: sınırsız kamera seansı", "Premium: unlimited camera sessions"),
    "coach.betaFree": ("Beta hareketler deneme hakkını harcamaz", "Beta moves don't use your free trials"),
    "coach.notOnDevice": ("Bu cihazda henüz kamera koçu açılabilen bir hareket yok.", "No camera-coached move is available on this device yet."),
    "coach.howTitle": ("Nasıl çalışır", "How it works"),
    "coach.how1": ("Telefonu yerleştir", "Place your phone"), "coach.how1Sub": ("Yaklaşık 2 metre uzağa, gerekli açıdan görecek şekilde.", "About 2 m away, at the angle the move needs."),
    "coach.how2": ("Kalibrasyon", "Calibration"), "coach.how2Sub": ("Birkaç saniye hareketsiz dur; koç vücudunu tanısın.", "Hold still for a few seconds so the coach can learn your frame."),
    "coach.how3": ("Hareket et, geri bildirim al", "Move and get feedback"), "coach.how3Sub": ("Tekrarlar, açıklık ve ölçebildiğimiz form ipuçları anlık gelir.", "Reps, range and the form cues we can measure arrive live."),
    "coach.capTitle": ("Koçun yetenekleri", "What the coach can do"),
    "coach.exercisesTitle": ("Kamera koçlu hareketler", "Camera-coached moves"),
    "coach.moreSoon": ("Yeni hareketler doğruluk ölçütlerini geçtikçe eklenecek.", "New moves will be added as they meet our accuracy criteria."),
    "coach.trustTitle": ("Güven ve gizlilik", "Trust and privacy"),
    "coach.criteriaTitle": ("Bir hareketi ne zaman 'doğrulandı' sayarız?", "When do we call a move 'validated'?"),
    "coach.criteriaBody": ("Bir hareket, en az 15 kişiyle yapılan testlerde şu ölçütleri karşılamadan beta etiketini kaybetmez:",
                           "A move keeps its beta label until tests with at least 15 people meet these criteria:"),
    "coach.c1": ("Tekrar sayımı %95 ve üzeri doğru", "Rep counting at least 95% accurate"),
    "coach.c2": ("Form hatalarının en az %80'i yakalanıyor", "At least 80% of form errors detected"),
    "coach.c3": ("Yanlış uyarı oranı %10 veya altı", "False alerts at most 10%"),
    "coach.c4": ("'Göremiyorum' durumu %15 veya altı", "'Can't see you' at most 15% of the time"),
    "coach.c5": ("Sonuçlar fizyoterapist gözlemiyle karşılaştırılır", "Results are compared with physiotherapist observation"),
    "coach.privacyTitle": ("Görüntün cihazında kalır", "Your video stays on your device"),
    "coach.privacyBody": ("Kamera görüntüsü yalnızca telefonunda işlenir; kaydedilmez ve hiçbir sunucuya gönderilmez. Saklanan tek şey tekrar ve açıklık gibi seans özetleridir.",
                          "Camera frames are processed only on your phone; they're never recorded or sent to a server. Only session summaries like reps and range are stored."),
    "coach.privacyShort": ("Görüntü cihazında işlenir, kaydedilmez.", "Video is processed on-device and never recorded."),
    "coach.betaTitle": ("Beta bir deneyim başlatıyorsun", "You're starting a beta experience"),
    "coach.betaBody": ("Bu hareketin kamera analizi henüz doğrulama testlerinden geçmedi. Tekrar sayısı ve ipuçları hatalı olabilir; vücudunu dinlemeye devam et.",
                       "Camera analysis for this move hasn't passed validation yet. Reps and cues may be wrong; keep listening to your body."),
    "coach.startBeta": ("Beta'yı başlat", "Start beta"),
    "cap.repsAndRange": ("Tekrar ve hareket açıklığı", "Reps and range of motion"),
    "cap.formCues": ("Form ipuçları", "Form cues"), "cap.symmetry": ("Sağ-sol karşılaştırma", "Left-right comparison"),
    "cap.tempo": ("Tempo analizi", "Tempo analysis"), "cap.report": ("Seans sonu hareket raporu", "Post-session movement report"),
    "capSub.repsAndRange": ("Faz takibiyle sayım, açı ile açıklık", "Phase-based counting, range from joint angles"),
    "capSub.formCues": ("Kamerayla güvenilir ölçülebilen hatalar için", "For errors a camera can measure reliably"),
    "capSub.symmetry": ("İki tarafın açıklığını karşılaştırır", "Compares range on both sides"),
    "capSub.tempo": ("İniş ve kalkış süreleri", "Lowering and rising times"),
    "capSub.report": ("Ölçülen değerler ve algılama güveni", "Measured values and detection confidence"),
}


def nest(lang_idx):
    root = {}
    for k, v in S.items():
        node = root
        parts = k.split(".")
        for p in parts[:-1]:
            node = node.setdefault(p, {})
        node[parts[-1]] = v[lang_idx]
    return root


def write(fname, block):
    path = os.path.join(TR_DIR, fname)
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    data["ev"] = block
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


if __name__ == "__main__":
    write("tr-TR.json", nest(0))
    en = nest(1)
    for f in ("en-US.json", "de-DE.json", "es-ES.json"):
        write(f, en)
    print(len(S), "keys")
