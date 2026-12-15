import json
from pathlib import Path
from datetime import datetime, timedelta, timezone
root = Path(__file__).resolve().parent.parent / 'assets/mock'
base = datetime(2026,11,17,5,30,tzinfo=timezone.utc)
def date(days=0): return (base+timedelta(days=days)).isoformat().replace('+00:00','Z')
files={}
def add(file, kind, id, **data):
    files.setdefault(file,[]).append(dict(kind=kind,id=id,isDemo=True,createdAt=date(),updatedAt=date(),**data))
u='USR-DEMO-001'; v='USR-DEMO-002'; r='TEH-CITY-D06'; r2='TEH-CITY-D02'; r3='ISF-CITY-D01'; a='AUTH-TEH-MUN-D06'
add('citizens','settings','app',seedVersion=8,userId='',onboarded=False,clockOffset=0,theme='system',textScale=1.0,highContrast=False,reduceMotion=False,latency=0,forcedError='',paymentFails=False,scenario='J-03',scenarioStep=0,sequence=300,searchHistory=[])
for id,name,region in [(u,'محمد رضایی',r),(v,'سارا احمدی',r2)]: add('citizens','profile',id,title=name,firstName=name.split()[0],residenceRegionId=region,regionId=region,interests=['خدمات محلی'],notifications=True)
for id,title,level,parent in [('IR','ایران','country',''),('TEH','استان تهران','province','IR'),('TEH-COUNTY','شهرستان تهران','county','TEH'),('TEH-CITY','شهر تهران','city','TEH-COUNTY'),(r,'تهران، منطقه ۶','urbanDistrict','TEH-CITY'),(r2,'تهران، منطقه ۲','urbanDistrict','TEH-CITY'),('ISF','استان اصفهان','province','IR'),('ISF-COUNTY','شهرستان اصفهان','county','ISF'),('ISF-CITY','شهر اصفهان','city','ISF-COUNTY'),(r3,'اصفهان، منطقه ۱','urbanDistrict','ISF-CITY')]: add('regions','region',id,title=title,level=level,parentId=parent)
for id,title,region in [(a,'شهرداری منطقه ۶',r),('AUTH-TEH-MUN-D02','شهرداری منطقه ۲',r2),('AUTH-ISF-MUN-D01','مدیریت محلی اصفهان',r3),('AUTH-COUNTY','فرمانداری',''),('AUTH-CENTER','مرکز خدمات شهروندی',''),('AUTH-UNKNOWN','مرجع نیازمند بررسی انسانی','')]: add('authorities','authority',id,title=title,regionId=region,isVerified=False,description='مثال مفهومی مسئولیت؛ بدون اتصال یا تأیید رسمی')
def add_service(sid, title, domain, mode, target, *, fee=0, schema='application', popularity=50, requirements=None, documents=None, duration='زمان تقریبی: ۳ دقیقه'):
 add('services','service',sid,title=title,domain=domain,deliveryMode=mode,target=target,authorityId=a if domain in ['civic','area'] else 'AUTH-CENTER',description=f'{title}؛ مسیر قابل پیگیری . این خدمت برای نمایش تجربه شهروند طراحی شده است.',requirements=requirements or ['انتخاب منطقه','شرح روشن درخواست','بازبینی و تأیید اطلاعات'],documents=documents or ['پیوست اختیاری'],audience='شهروند',duration=duration,fee=fee,schemaId=schema,popularity=popularity,regionIds=[r,r2,r3])
# Journey deep-link services keep stable IDs used by routes, centers, and demos.
journey=[
 ('SRV-001','ثبت گزارش مشکل محلی','civic','native','/civic/reports/new','issue',99),
 ('SRV-003','رزرو نوبت مراجعه اداری','services','integrated','/appointments/new','application',97),
 ('SRV-004','پیگیری پرونده شهروندی','services','native','/inbox','application',96),
 ('SRV-005','مشاهده مراکز خدمات منطقه','area','native','/area/map','application',95),
 ('SRV-006','اطلاع از پروژه‌های محلی','area','native','/area?section=projects','application',94),
 ('SRV-007','ثبت پیشنهاد منطقه‌ای','civic','native','/civic/suggestions/new','application',93),
 ('SRV-008','شرکت در نظرسنجی عمومی غیررسمی','civic','native','/civic?section=polls','application',92),
 ('SRV-009','اعلام علاقه‌مندی به داوطلبی','civic','native','/civic?section=volunteer','application',91),
 ('SRV-010','راهنمای ایمنی و بحران','safety','federated','/safety','application',90),
 ('SRV-011','راهنمای امور عمومی و تشکل‌ها','public','federated','/public/organizations','application',89),
 ('SRV-012','اطلس تقسیمات کشوری','public','integrated','/public/divisions','application',88),
 ('SRV-013','راهنمای امور اتباع','public','federated','/public/immigration','application',87),
 ('SRV-014','راهنمای اطلاعیه‌های انتخابات','public','federated','/public/elections','application',86),
]
for sid,title,domain,mode,target,schema,pop in journey:
 add_service(sid,title,domain,mode,target,schema=schema,popularity=pop)
# MoI apply catalog: SRV-002 first, SRV-015 fee demo, then SRV-016…SRV-065.
moi=[
 ('ngo','صدور مجوز پروانه تأسیس سمن ملی و استانی'),
 ('ngo','تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد'),
 ('ngo','درخواست صدور مجوز فعالیت سازمان‌های غیردولتی خارجی در ایران (انجمن‌های دوستی)'),
 ('ngo','نظارت بر مجامع عمومی و اعلام به ثبت شرکت‌ها'),
 ('ngo','صدور مجوز پروانه تأسیس شبکه موضوعی'),
 ('ngo','تمدید وضعیت سازمان‌های مردم‌نهاد'),
 ('ngo','ارتقای وضعیت سازمان‌های مردم‌نهاد'),
 ('ngo','ارائه گزارش عملکرد سازمان‌های مردم‌نهاد'),
 ('ngo','درخواست تکمیل اطلاعات پرونده سازمان‌های مردم‌نهاد'),
 ('ngo','رسیدگی به شکایات از سازمان‌های مردم‌نهاد'),
 ('ngo','نظارت بر عملکرد فعالیت سازمان‌های مردم‌نهاد و مجامع عمومی آن‌ها'),
 ('passengers','اطلاعات مسافرین'),
 ('adminViolations','رسیدگی به درخواست‌های تخلفات اداری در سطح خانواده وزارت کشور'),
 ('adminViolations','رسیدگی به تخلفات دهیاران، شهرداران'),
 ('adminViolations','تجدیدنظر تخلفات اداری'),
 ('elections','اطلاع‌رسانی مکانی شعب اخذ رأی سراسر کشور'),
 ('elections','ثبت‌نام داوطلبین انتخابات و اعلام فهرست نامزدهای تأییدشده'),
 ('elections','اخذ رأی و احراز هویت رأی‌دهندگان'),
 ('elections','اعلام نتایج انتخابات'),
 ('elections','رسیدگی به شکایات انتخابات'),
 ('councils','رسیدگی به اعتراضات اشخاص حقیقی و حقوقی به مصوبه اجرایی‌شده مغایر با قانون شوراها (تبصره ۲ ماده ۹۰ قانون شوراها)'),
 ('councils','رسیدگی به اتهامات موضوع ماده ۹۲ قانون شوراها در مورد اعضای شورای استان و شورای عالی استان‌ها (بند ۲ و ۳ ماده ۹۳ قانون شوراها)'),
 ('councils','رسیدگی به موارد تخلف از قانون شوراها (تبصره ۲ ماده ۸۹ قانون شوراها)'),
 ('councils','صدور مجوز اجرای مقررات ماده ۲ قانون نوسازی و عمران شهری'),
 ('councils','صدور مجوز تأسیس شهرداری'),
 ('councils','رسیدگی به شکایات در خصوص موارد تخلف از قانون شوراها'),
 ('religiousMinorities','درخواست صدور پروانه فعالیت انجمن‌های اقلیت‌های دینی (کلیمیان، مسیحیان، زرتشتیان)'),
 ('religiousMinorities','درخواست صدور مجوز تأسیس دفاتر شهرستانی انجمن‌های اقلیت‌های دینی'),
 ('religiousMinorities','درخواست صدور مجوز تأسیس شعب استانی انجمن‌های اقلیت‌های دینی'),
 ('religiousMinorities','تمدید پروانه فعالیت تشکل‌های مشمول قانون فعالیت انجمن اقلیت‌های دینی'),
 ('religiousMinorities','درخواست انحلال انجمن‌های اقلیت‌های دینی'),
 ('parties','صدور پروانه فعالیت تشکل‌های مشمول قانون فعالیت احزاب و جمعیت‌ها'),
 ('parties','صدور مجوز دفاتر فرعی احزاب و گروه‌های سیاسی و در سطح استان و شهرستان‌ها'),
 ('parties','صدور مجوز تأسیس شعبه احزاب در سطح مراکز استان'),
 ('parties','نظارت بر مجامع عمومی سالیانه احزاب و تشکل‌های سیاسی (کنگره)'),
 ('parties','ائتلاف احزاب (جبهه)'),
 ('parties','رسیدگی به شکایات از احزاب و تشکل‌های سیاسی'),
 ('parties','صدور مجوز راهپیمایی'),
 ('parties','صدور مجوز برگزاری تجمعات و مراسم در مکان مسقف'),
 ('parties','انحلال پروانه احزاب و گروه‌های سیاسی'),
 ('complaints','رسیدگی به شکایت از خانواده وزارت کشور، ستاد و صف'),
 ('complaints','رسیدگی به شکایات انتخابات'),
 ('immigration','درخواست صدور پروانه ازدواج بانوان ایرانی با مردان خارجی'),
 ('immigration','درخواست اعطای تابعیت و تعیین تکلیف فرزندان حاصل از ازدواج مردان خارجی با زنان ایرانی'),
 ('immigration','درخواست صدور مجوز اجرای پروژه برای پناهندگان توسط سازمان‌های غیردولتی (داخلی و بین‌المللی)'),
 ('immigration','درخواست تمدید روادید گذرنامه‌های خانواری اتباع'),
 ('immigration','درخواست صدور و تمدید مجوز فعالیت سازمان‌های غیردولتی بین‌المللی در امور پناهندگان'),
 ('immigration','درخواست صدور و تجدید کارت شناسایی پناهندگان'),
 ('immigration','پذیرش، نگهداری و اخراج اتباع خارجی غیرمجاز و متخلف'),
 ('divisions','درخواست رسیدگی به درخواست‌ها و موضوعات تقسیمات کشوری'),
 ('selection','رسیدگی به شکایات گزینش'),
 ('borderPrograms','رسیدگی، تصویب و نظارت بر برنامه‌های مرزی'),
]
assert len(moi)==52
moi_ids=['SRV-002','SRV-015']+[f'SRV-{i:03}' for i in range(16,66)]
assert len(moi_ids)==52
for n,(sid,(domain,title)) in enumerate(zip(moi_ids,moi)):
 if sid=='SRV-002':
  add_service(sid,title,domain,'native','apply',fee=250000,schema='ngoRegister',popularity=98-n,duration='زمان تقریبی: ۱۲ دقیقه',requirements=['اطلاعات هویت و نام‌های پیشنهادی سمن','موضوع، حوزه و محور فعالیت','محل دفتر و راه‌های ارتباطی','مفاد اساسنامه و ساختار هیئت مدیره','پرداخت هزینه نمایشی و بازبینی نهایی'],documents=['بدون پیوست در نسخه'])
 elif sid=='SRV-015':
  add_service(sid,title,domain,'native','apply',fee=150000,popularity=98-n)
 else:
  add_service(sid,title,domain,'native','apply',fee=0,popularity=98-n)

for id,fields in [('application',[('title','عنوان درخواست',True,3),('description','شرح درخواست',True,10)]),('issue',[('title','عنوان گزارش',True,3),('description','شرح مشکل',True,10),('location','نشانی',True,5)]),('suggestion',[('title','عنوان پیشنهاد',True,3),('description','شرح پیشنهاد',True,10)]),('incident',[('title','نوع حادثه',True,3),('description','شرح حادثه',True,10)]),('ngoRegister',[('title','نام پیشنهادی سمن',True,3),('description','هدف و بیان مساله',True,10)])]:
 add('services','schema',id,fields=[dict(id=k,label=l,required=req,min=mn,max=1000) for k,l,req,mn in fields])
for region,auth in [(r,a),(r2,'AUTH-TEH-MUN-D02'),(r3,'AUTH-ISF-MUN-D01')]:
 for cat in ['waste_collection','lighting','road','obstruction','green_space']:
  add('authorities','rule',f'DEMO-RULE-{cat}-{region}',category=cat,regionId=region,authorityId=auth,priority=100,version=1,explanation='موضوع در گروه خدمات شهری و منطقه انتخابی قرار می‌گیرد؛ این پیشنهاد تعیین صلاحیت قانونی نیست.')
ref=lambda group,code: {'group':group,'code':code}
ngo_case_values={
 'organization':ref('NGOTYPE','NGOTYPE01'),
 'activityAxis':ref('NGOAXIS','NGOAXIS02'),
 'activityField':ref('NGOAREA','NGOAREA07'),
 'activitySubject':ref('NGOSUBJECT','NGOSUBJECT037'),
 'scope':ref('SCOPE','SCOPE01'),
 'boardType':ref('MANAGETYPE','MANAGETYPE01'),
 'ngoName1':'انجمن یاران محله فاطمی',
 'ngoName2':'کانون مشارکت محلی فاطمی',
 'ngoName3':'انجمن فرهنگ شهروندی منطقه ۶',
 'ngoObjective':'ارتقای فرهنگ شهروندی و مشارکت محلی در منطقه ۶ تهران از طریق کارگاه‌های آموزشی و نشست‌های محله.',
 'ngoExecutive':'اجرای کارگاه‌های فصلی فرهنگ شهروندی، تشکیل کارگروه محله و انتشار راهنمای مشارکت محلی.',
 'ngoReason':'کمبود آموزش‌های کاربردی فرهنگ شهروندی و نبود نهاد محلی پایدار برای پیگیری پیشنهادهای اهالی محله فاطمی.',
 'permanentAddress':'تهران، منطقه ۶، خیابان فاطمی، کوچه سرو، پلاک ۱۲',
 'NGOphnumber':'02188990011',
 'ngoFax':'02188990012',
 'NGOmail':'fatemi.yaran@example.com',
 'poBox':'1415735841',
 'membershipList':[ref('NGO_membershipType','official'),ref('NGO_membershipType','honorary')],
 'finSourceList':[ref('NGO_finSourceType','peopleDonation'),ref('NGO_finSourceType','membershipPayment')],
}
case_data=[('CASE-DEMO-000218','گزارش مشکل جمع‌آوری پسماند','submitted','localIssue',u,r),('CASE-DEMO-000112','انجمن یاران محله فاطمی','actionRequired','ngoRegister',u,r),('CASE-DEMO-000097','پرسش درباره فضای سبز محله','resolved','serviceApplication',u,r),('CASE-DEMO-000083','پیشنهاد مسیر پیاده‌روی','underReview','suggestion',u,r),('CASE-DEMO-000084','پیشنهاد کتابخانه محله','underReview','suggestion',v,r2)]
for cid,title,status,typ,owner,region in case_data:
 auth='AUTH-CENTER' if typ=='ngoRegister' else (a if region==r else 'AUTH-TEH-MUN-D02')
 sid='SRV-001' if typ=='localIssue' else 'SRV-002'
 fields=dict(ownerId=owner,title=title,status=status,caseType=typ,regionId=region,authorityId=auth,serviceId=sid,description='این شرح برای نمایش مسیر ثبت و پیگیری درخواست شهروند است.',location='خیابان فاطمی، نزدیک تقاطع کارگر',actionDescription='تکمیل توضیحات درخواست' if status=='actionRequired' else '',attachments=[],issueId='ISS-DEMO-000218' if typ=='localIssue' else '')
 if typ=='ngoRegister':
  fields.update(description=ngo_case_values['ngoReason'],location=ngo_case_values['permanentAddress'],actionDescription='تکمیل تمایز نام‌های پیشنهادی و توضیح دقیق‌تر شیوه اجرای فعالیت‌های فرهنگ شهروندی',fee=250000,trackNumber='0021000112',ngoValues=ngo_case_values)
 add('cases','case',cid,**fields)
 history=['submitted'] if status=='submitted' else ['submitted','underReview',status] if status!='underReview' else ['submitted','underReview']
 ngo_msgs={'submitted':'درخواست صدور پروانه تأسیس سمن ثبت شد.','underReview':'پرونده برای بررسی نام‌های پیشنهادی، حوزه و محور فعالیت ارجاع شد.','actionRequired':'برای ادامه رسیدگی، توضیح تکمیلی درباره تمایز نام‌های پیشنهادی و شیوه اجرا لازم است.'}
 for n,st in enumerate(history):
  msg=ngo_msgs.get(st,'رویداد رسیدگی') if typ=='ngoRegister' else 'رویداد رسیدگی'
  add('cases','event',f'EVT-{cid}-{n}',caseId=cid,ownerId=owner,status=st,type='SeedEvent',message=msg,authorityId=auth,occurredAt=date(-3+n))
add('cases','issue','ISS-DEMO-000218',ownerId=u,caseId='CASE-DEMO-000218',category='waste_collection',description='چند روز است پسماند محله جمع‌آوری نشده است.',regionId=r,location='تهران، منطقه ۶، خیابان فاطمی، نزدیک تقاطع کارگر',authorityId=a,mapX=0.45,mapY=0.55,attachments=[])
add('cases','draft','DRF-DEMO-000001',ownerId=u,serviceId='SRV-016',schemaId='application',title='پرسش درباره خدمات محله',description='درباره خدمات محلی اطلاعات بیشتری می‌خواهم.',regionId=r,status='draft',step=1,attachments=[],idempotencyKey='DRF-DEMO-000001',caseType='serviceApplication')
for i in range(6):
 region=[r,r,r,r2,r2,r3][i]; center=f'CTR-{i+1:03}'
 add('centers','center',center,title=['خانه خدمات فاطمی','مرکز اداری سرو','خانه شهروند لاله','مرکز خدمات نیایش','دفتر اداری آسمان','خانه خدمات اصفهان'][i],regionId=region,category=['service','administrative','safety'][i%3],address='نشانی: میدان مرکزی، کوچه شهروند، پلاک ۱۲',phone='DEMO-PHONE — قابل تماس نیست',hours='شنبه تا چهارشنبه، ۸ تا ۱۴',authorityId='AUTH-CENTER',serviceIds=['SRV-002','SRV-003','SRV-015'],x=[.25,.7,.45,.3,.65,.5][i],y=[.3,.45,.75,.35,.7,.5][i])
 for j in range(3): add('centers','slot',f'SLOT-{i+1:03}-{j}',centerId=center,serviceId='SRV-003',startsAt=date(1+j),capacity=1,reserved=1 if i==0 and j==0 else 0)
add('centers','appointment','APT-DEMO-000042',ownerId=u,serviceId='SRV-003',centerId='CTR-001',slotId='SLOT-001-0',status='confirmed')
for i,(title,region,progress) in enumerate([('بهسازی پیاده‌راه محله',r,65),('بازآفرینی بوستان کوچک',r,100),('نوسازی روشنایی معابر',r2,40),('بهسازی خانه محله',r3,25)],1): add('projects','project',f'PRJ-{i:03}',title=title,regionId=region,progress=progress,status='completed' if progress==100 else 'active',authorityId=a if region==r else 'AUTH-CENTER',description='پروژه برای نمایش پیشرفت و پاسخ‌گویی محلی. درصدها شاخص پیشرفت هستند.',milestones=['مطالعه','آغاز اجرا','ارزیابی و پایان'])
for i,region in enumerate([r,r2,r3,''],1): add('notices','notice',f'NOTICE-{i:03}',title=['برنامه نشست محله فاطمی','معرفی خدمات منطقه ۲','کارگاه آشنایی با خدمات محلی','آشنایی با کشور.دیجیتال'][i-1],regionId=region,body='این اطلاعیه برای نمایش تجربه شهروند است. برنامه، زمان یا رویداد واقعی اعلام نمی‌شود.',publisher='مرجع محلی',source='Demo Content',publishedAt=date(-1))
for i,region,days in [(1,r,2),(2,r,-1),(3,r2,1)]: add('alerts','alert',f'ALERT-{i:03}',title=['تمرین آمادگی محله','تمرین پایان‌یافته اطلاع‌رسانی','تمرین هماهنگی منطقه ۲'][i-1],regionId=region,severity='متوسط',issuedAt=date(-2),validUntil=date(days),publisher='مرکز هماهنگی بحران',body='این هشدار اعلام وضعیت اضطراری نیست؛ هیچ وضعیت واقعی اضطراری یا دستور عملیاتی را اعلام نمی‌کند.')
for i,region in enumerate([r,r2,r3],1): add('alerts','shelter',f'SHELTER-{i:03}',title=f'مرکز اسکان {i}',regionId=region,capacity=120+i*20,asOf=date(),x=.2*i,y=.25*i,description='ظرفیت فرضی و نقشه فاقد اعتبار مکانی؛ مسیر واقعی ارائه نمی‌شود.')
for i,(question,region,end) in enumerate([('اولویت بهبود محله شما چیست؟',r,5),('کدام فعالیت فرهنگی جذاب‌تر است؟','',-1),('بهترین زمان نشست محله چیست؟','',7)],1): add('civic','poll',f'POLL-{i:03}',title=question,regionId=region,options=['فضای سبز','پیاده‌راه','خدمات محله'] if i<3 else ['صبح','عصر','آخر هفته'],counts=[12,8,5],startsAt=date(-3),endsAt=date(end),publisher='دبیرخانه مشارکت',description='هدف: شناخت ترجیح محلی. نتایج تنها برای نمایش محاسبه می‌شوند.',allowChange=False,isOfficial=False)
add('civic','vote','VOTE-SEED',ownerId=u,pollId='POLL-003',option=1)
for i,owner,case in [(1,u,'CASE-DEMO-000083'),(2,v,'CASE-DEMO-000084')]: add('civic','suggestion',f'SUG-{i:03}',ownerId=owner,caseId=case,title='پیشنهاد مسیر پیاده‌روی' if i==1 else 'پیشنهاد کتابخانه محله',description='پیشنهاد برای بهبود دسترسی شهروندان',regionId=r if i==1 else r2)
for i in [1,2]: add('civic','campaign',f'VOL-{i:03}',title='همراهان سبز محله' if i==1 else 'کتاب‌یاران محله',regionId=r,capacity=10,registered=2 if i==1 else 10,status='active' if i==1 else 'full',startsAt=date(4),publisher='خانه محله',conditions='ثبت علاقه‌مندی بدون تعهد واقعی؛ اطلاعات تماس واقعی لازم نیست.',description='هیچ فردی به فعالیت واقعی متصل نمی‌شود.')
for i,(title,body,target) in enumerate([('تکمیل اطلاعات پرونده سمن','مرکز خدمات شهروندی برای ادامه صدور پروانه تأسیس، توضیحات تکمیلی درخواست کرده است.','/inbox/CASE-DEMO-000112'),('گزارش ثبت شد','برای مشاهده اطلاعات وارد جزئیات شوید.','/inbox/CASE-DEMO-000218'),('نوبت تأیید شد','برای مشاهده اطلاعات وارد جزئیات شوید.','/appointments'),('نشست محله','برای مشاهده اطلاعات وارد جزئیات شوید.','/area/notices/NOTICE-001'),('تمرین اطلاع‌رسانی محله','برای مشاهده اطلاعات وارد جزئیات شوید.','/safety/alerts/ALERT-001')],1): add('notices','notification',f'NTF-{i:03}',ownerId=u,title=title,body=body,target=target,isRead=i>3,type='sample',publisher='مرکز اعلان محلی')
for i,(topic,title,body) in enumerate([
 ('elections','اطلاعات انتخابات','این محتوا تقویم، حوزه، مرکز اخذ رأی یا مقررات معتبر انتخابات نیست. برای اطلاعات واقعی، اطلاعیه مرجع رسمی را بررسی کنید. این بخش فقط مراحل یافتن عنوان، ناشر و تاریخ اعتبار اطلاعیه را آموزش می‌دهد.'),
 ('organizations','تشکل‌ها و احزاب','در فرایند، ابتدا عنوان درخواست و مرجع بررسی مشخص می‌شود؛ سپس مدارک فرضی بازبینی می‌شوند. این متن بیان مقررات معتبر یا تأیید صلاحیت نیست.'),
 ('immigration','راهنمای امور اتباع','این مثال صرفاً مسیر یافتن راهنمای مرجع رسمی را توضیح می‌دهد. هیچ شماره گذرنامه، وضعیت اقامت یا اطلاعات حساس لازم نیست؛ هیچ نتیجه حقوقی اعلام نمی‌شود.'),
 ('divisions','تقسیمات کشوری','ساختار استان، شهرستان، شهر و منطقه شهری. داده جغرافیایی مرجع رسمی نیست.'),
 ('safety','آشنایی با هشدار','عنوان، ناشر، محدوده و تاریخ اعتبار هشدار را بررسی کنید. برای شرایط واقعی از کانال‌های رسمی استفاده کنید؛ این برنامه مرجع اضطراری نیست.'),
 ('services','راهنمای ثبت درخواست','خدمت را پیدا کنید، شرایط را بخوانید، فرم را تکمیل و بازبینی کنید. پس از تأیید، شناسه در کارتابل نمایش داده می‌شود.'),
 ('privacy','حریم خصوصی','همه اطلاعات در همین دستگاه ذخیره می‌شوند. اطلاعات شخصی واقعی وارد نکنید. با بازنشانی داده‌ها تغییرات شما پاک می‌شوند.'),
 ('help','راهنمای پیگیری','پرونده خود را از کارتابل یا دستیار انتخاب کنید. آخرین رویداد و مرجع پیشنهادی از مخزن محلی مشترک خوانده می‌شوند.')],1): add('guides','guide',f'GUIDE-{i:03}',topic=topic,title=title,body=body,source='محتوای آموزشی',publisher='گروه محتوا',validUntil=date(30),isOfficial=False)
for i,title in enumerate(['کشف خدمت','تکمیل کمک‌شده فرم','پیگیری پرونده','گزارش مشکل محلی'],1): add('assistant_scenarios','scenario',f'AJ-{i:02}',title=title)
for i,(title,subtitle,destination,color,details) in enumerate([
 ('سازمان‌های مردم‌نهاد','خدمات صدور، تمدید و پیگیری پروانه سمن‌ها','/services/category/ngo','primary',['صدور و تمدید پروانه','پیگیری آنلاین','بدون مراجعه حضوری']),
 ('دستیار هوشمند','سوال بپرسید و مسیر مناسب را پیدا کنید','assistant','teal',['پاسخ فوری','پیشنهاد مسیر خدمت','۲۴ ساعته']),
 ('انجمن‌های اقلیت‌های دینی','پروانه فعالیت و مجوز دفاتر و شعب','/services/category/religiousMinorities','ink',['پروانه فعالیت','مجوز دفتر و شعبه','پیگیری درخواست']),
],1): add('banners','banner',f'BANNER-{i:03}',title=title,subtitle=subtitle,destination=destination,color=color,details=details,sortOrder=i)
add('wallet','wallet','WAL-DEMO-001',ownerId=u,balance=2500000,status='active',dailySpent=150000,dailyLimit=5000000)
add('wallet','wallet','WAL-DEMO-002',ownerId=v,balance=80000,status='active',dailySpent=0,dailyLimit=5000000)
add('wallet','payment','PAY-DEMO-000201',ownerId=u,type='topUp',method='wallet',title='شارژ کیف پول',amount=3000000,status='success',receiptNumber='RECEIPT-PAY-DEMO-000201',draftId='',caseId='',createdAt=date(-7),updatedAt=date(-7))
add('wallet','payment','PAY-DEMO-000202',ownerId=u,type='fee',method='wallet',title='تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد',amount=150000,status='success',receiptNumber='RECEIPT-PAY-DEMO-000202',draftId='DRF-DEMO-000014',caseId='',serviceId='SRV-015',createdAt=date(-5),updatedAt=date(-5))
add('wallet','payment','PAY-DEMO-000203',ownerId=u,type='fee',method='wallet',title='تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد',amount=150000,status='failed',receiptNumber='',draftId='DRF-DEMO-000015',caseId='',serviceId='SRV-015',createdAt=date(-4),updatedAt=date(-4))
add('wallet','payment','PAY-DEMO-000204',ownerId=u,type='refund',method='wallet',title='استرداد هزینه خدمت',amount=50000,status='refunded',receiptNumber='RECEIPT-PAY-DEMO-000204',draftId='',caseId='',serviceId='SRV-015',createdAt=date(-3),updatedAt=date(-3))
add('wallet','draft','DRF-DEMO-000014',ownerId=u,serviceId='SRV-015',schemaId='application',title='تطبیق پروانه سمن — نمونه پرداخت‌شده',description='پیش‌نویس نمایشی با پرداخت موفق برای تاریخچه کیف پول.',regionId=r,status='draft',step=3,attachments=[],idempotencyKey='DRF-DEMO-000014',caseType='serviceApplication',caseId='',createdAt=date(-5),updatedAt=date(-5))
add('wallet','draft','DRF-DEMO-000015',ownerId=u,serviceId='SRV-015',schemaId='application',title='تطبیق پروانه سمن — در انتظار پرداخت',description='پیش‌نویس نمایشی با هزینه پرداخت‌نشده برای بخش بدهی‌های کیف پول.',regionId=r,status='draft',step=3,attachments=[],idempotencyKey='DRF-DEMO-000015',caseType='serviceApplication',caseId='',createdAt=date(-4),updatedAt=date(-4))
for name,data in files.items(): (root/f'{name}.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
(root/'seed_manifest.json').write_text(json.dumps(dict(version=8,baseTime=date(),files=[f'{f}.json' for f in files]),ensure_ascii=False,indent=2)+'\n')
