from PIL import Image, ImageDraw, ImageFont
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pathlib import Path
import math

ROOT=Path(r'C:\6th semester\MAD\GroupNo_A2')
ASSET=ROOT/'HCI_Lab_11_Assets'
ASSET.mkdir(exist_ok=True)
NAVY='#14243A'; BLUE='#2563EB'; TEAL='#14B8A6'; PALE='#F3F7FC'; INK='#182638'; MUTED='#64748B'; GREEN='#16A34A'; GOLD='#F59E0B'
FONT='C:/Windows/Fonts/arial.ttf'; BOLD='C:/Windows/Fonts/arialbd.ttf'
def ft(size,b=False):
    try:return ImageFont.truetype(BOLD if b else FONT,size)
    except:return ImageFont.load_default()
def rr(d,box,r,fill,outline=None,w=1): d.rounded_rectangle(box,radius=r,fill=fill,outline=outline,width=w)
def label(d,xy,s,size=14,color=INK,b=False): d.text(xy,s,font=ft(size,b),fill=color)

def phone_screen(title, app, accent, page, subtitle=None):
    im=Image.new('RGB',(420,900),'#EAF0F7'); d=ImageDraw.Draw(im)
    # device bezel
    rr(d,(42,16,378,884),34,'#0E1726')
    rr(d,(52,27,368,873),27,'#FFFFFF')
    # status/nav
    label(d,(72,44),'9:41',13,NAVY,True); label(d,(310,44),'● ● ▰',12,NAVY)
    rr(d,(160,61,260,70),5,'#E8EDF4')
    # content area
    label(d,(72,91),app,14,accent,True)
    label(d,(72,119),title,25,NAVY,True)
    if subtitle: label(d,(72,154),subtitle,12,MUTED)
    y=187
    def card(h,fill='#F8FAFD'):
        nonlocal y
        rr(d,(70,y,350,y+h),18,fill,'#E5EAF1'); y+=h+12
    def button(txt):
        nonlocal y
        rr(d,(70,y,350,y+48),14,accent); label(d,(0,0),'',1)
        bb=d.textbbox((0,0),txt,font=ft(14,True)); d.text(((420-(bb[2]-bb[0]))/2,y+14),txt,font=ft(14,True),fill='white'); y+=62
    def tiny(txt,yy=None):
        label(d,(82,yy if yy is not None else y),txt,12,MUTED)
    if page=='login':
        rr(d,(169,191,251,273),22,accent); label(d,(196,210),'U',40,'white',True)
        y=294; label(d,(72,y),'Student email or ID',12,MUTED,True); y+=23
        card(46); y-=18; label(d,(86,y),'name@university.edu',13,'#94A3B8'); y+=50
        label(d,(72,y),'Password',12,MUTED,True); y+=23
        card(46); y-=18; label(d,(86,y),'••••••••••',15,'#94A3B8'); y+=55
        button('Log in'); label(d,(125,y),'Forgot password?',12,accent,True); y+=32
        label(d,(110,y),'New here? Create account',12,MUTED)
    elif page=='home':
        tiny('Good morning, Ayesha',190); y=220
        card(48); y-=18; label(d,(86,y),'Search courses',14,'#94A3B8'); y+=54
        label(d,(72,y),'Browse categories',15,NAVY,True); y+=28
        for txt in ['Computer Science','Business','Engineering']:
            rr(d,(70,y,350,y+38),12,'#EEF4FF'); label(d,(84,y+11),txt,12,accent,True); y+=46
        label(d,(72,y+2),'Recommended for you',15,NAVY,True); y+=32
        card(115); y-=100; label(d,(86,y),'CS 301  •  Data Structures',14,NAVY,True); y+=28; label(d,(86,y),'Dr. Sara Ahmed   ·   3 credits',12,MUTED); y+=34; rr(d,(86,y,196,y+28),10,'#DBEAFE'); label(d,(96,y+7),'View course',11,accent,True); y+=55
        label(d,(92,820),'Home       Courses       My Reg.       Profile',10,MUTED,True)
    elif page=='listing':
        card(48); y-=18; label(d,(86,y),'Search by title or code',13,'#94A3B8'); y+=55
        courses=[('CS 301','Data Structures','Dr. Sara Ahmed','3 credits · Mon/Wed 10:00','12 seats left'),('CS 315','Human Computer Interaction','Mr. Bilal Khan','3 credits · Tue/Thu 11:30','Open'),('CS 330','Database Systems','Dr. Hina Malik','4 credits · Mon/Wed 14:00','Waitlist')]
        for code,name,ins,meta,status in courses:
            card(150); yy=y-150+18; label(d,(86,yy),code,11,accent,True); label(d,(86,yy+24),name,14,NAVY,True); label(d,(86,yy+50),ins,11,MUTED); label(d,(86,yy+70),meta,10,MUTED); rr(d,(86,yy+96,174,yy+122),9,'#E8F7F2' if status!='Waitlist' else '#FFF4D6'); label(d,(94,yy+103),status,10,GREEN if status!='Waitlist' else '#A16207',True); label(d,(258,yy+102),'Details ›',11,accent,True)
        label(d,(92,820),'Home       Courses       My Reg.       Profile',10,MUTED,True)
    elif page=='details':
        label(d,(72,y),'CS 301  ·  COMPUTER SCIENCE',11,accent,True); y+=27; label(d,(72,y),'Data Structures',22,NAVY,True); y+=39
        card(86); yy=y-86+16; label(d,(86,yy),'Dr. Sara Ahmed',14,NAVY,True); label(d,(86,yy+27),'PhD Computer Science · 8 years teaching',10,MUTED); label(d,(86,yy+51),'Specializes in algorithms and data systems.',10,MUTED); y+=3
        label(d,(72,y),'Course overview',15,NAVY,True); y+=28
        card(112); yy=y-112+17; label(d,(86,yy),'Learn how data is organized, stored, and',11,INK); label(d,(86,yy+21),'processed using lists, trees, graphs, and',11,INK); label(d,(86,yy+42),'hash tables. Includes practical lab work.',11,INK); label(d,(86,yy+75),'Prerequisite: Programming II',10,MUTED,True); y+=4
        card(89); yy=y-89+16; label(d,(86,yy),'3 credits     Mon / Wed · 10:00–11:15',11,NAVY,True); label(d,(86,yy+29),'Duration: 16 weeks · Room B-204',10,MUTED); y+=4
        button('Register now')
    elif page=='registration':
        label(d,(72,y),'STUDENT',11,accent,True); y+=25; card(76); yy=y-76+17; label(d,(86,yy),'Ayesha Khan  ·  24-CS-118',13,NAVY,True); label(d,(86,yy+27),'Semester Fall 2026',11,MUTED); y+=5
        label(d,(72,y),'SELECTED COURSE',11,accent,True); y+=25; card(118); yy=y-118+16; label(d,(86,yy),'CS 301 · Data Structures',14,NAVY,True); label(d,(86,yy+29),'Dr. Sara Ahmed · 3 credits',11,MUTED); label(d,(86,yy+52),'Mon / Wed · 10:00–11:15',11,MUTED); label(d,(86,yy+78),'Seat available',10,GREEN,True); y+=8
        label(d,(72,y),'Semester',12,MUTED,True); y+=20; card(44); y-=17; label(d,(86,y),'Fall 2026 (selected)',12,NAVY); y+=48
        label(d,(83,y),'Schedule checked',10,MUTED); y+=37; button('Confirm registration')
    elif page=='confirmation' and app=='MEDIBOOK':
        rr(d,(154,208,266,320),56,'#E8F7F4'); label(d,(181,248),'OK',29,GREEN,True)
        label(d,(94,345),'Appointment confirmed',19,NAVY,True); label(d,(104,378),'Your visit is booked.',11,MUTED)
        y=420; card(139); yy=y-139+18
        label(d,(86,yy),'Dr. Maya Rahman',14,NAVY,True); label(d,(86,yy+30),'Cardiology · Mon, Dec 14',11,MUTED); label(d,(86,yy+54),'9:30 AM · Main Clinic, Room 4',11,MUTED); label(d,(86,yy+87),'Booking ID: MB-261214',11,MUTED); label(d,(86,yy+112),'Confirmation sent to your email',10,GREEN,True)
        y+=151; button('View appointments')
        label(d,(91,820),'Home       Doctors       Visits       Profile',9,MUTED,True)
    elif page=='confirmation':
        rr(d,(154,208,266,320),56,'#E8F7F2'); label(d,(181,248),'OK',29,GREEN,True)
        label(d,(100,345),'Registration confirmed',19,NAVY,True); label(d,(100,378),'Your seat is reserved for Fall 2026.',11,MUTED)
        y=420; card(139); yy=y-139+18
        label(d,(86,yy),'CS 301 · Data Structures',14,NAVY,True); label(d,(86,yy+30),'Mon / Wed · 10:00–11:15',11,MUTED); label(d,(86,yy+54),'Registration ID: UE-26118',11,MUTED); label(d,(86,yy+87),'Fall 2026 · 3 credits',11,MUTED); label(d,(86,yy+112),'Confirmation sent to student email',10,GREEN,True)
        y+=151; button('View my registrations')
        label(d,(91,820),'Home       Courses       My Reg.       Profile',10,MUTED,True)
    elif page=='doctor_home':
        tiny('Good morning, Ayesha',190); y=220
        card(48); y-=18; label(d,(86,y),'Search doctors or clinics',13,'#94A3B8'); y+=56
        label(d,(72,y),'Specialties',15,NAVY,True); y+=28
        for txt in ['Dentist','Cardiologist','Dermatologist']:
            rr(d,(70,y,350,y+38),12,'#E8F7F4'); label(d,(86,y+11),txt,12,accent,True); y+=47
        label(d,(72,y),'Top doctors',15,NAVY,True); y+=29
        card(119); yy=y-119+16; label(d,(86,yy),'Dr. Maya Rahman',14,NAVY,True); label(d,(86,yy+26),'Cardiologist · Rating 4.9',11,MUTED); label(d,(86,yy+48),'12 years experience',11,MUTED); label(d,(86,yy+79),'From $35 / visit',11,accent,True); y+=5
        button('Browse doctors'); label(d,(91,820),'Home       Doctors       Visits       Profile',9,MUTED,True)
    elif page=='doctors':
        card(48); y-=18; label(d,(86,y),'Search specialists',13,'#94A3B8'); y+=56
        doctors=[('Dr. Maya Rahman','Cardiologist','Rating 4.9 · 12 years','$35'),('Dr. Omar Farooq','Dentist','Rating 4.8 · 9 years','$25'),('Dr. Lina Ahmed','Dermatologist','Rating 4.9 · 11 years','$30')]
        for nm,sp,rate,fee in doctors:
            card(153); yy=y-153+15; rr(d,(86,yy,146,yy+59),18,'#E8F0FE'); label(d,(104,yy+19),nm.split()[-1][0],20,accent,True); label(d,(160,yy+3),nm,13,NAVY,True); label(d,(160,yy+28),sp,11,accent,True); label(d,(160,yy+50),rate,10,MUTED); label(d,(86,yy+78),'Consultation',10,MUTED); label(d,(241,yy+78),fee,12,NAVY,True); rr(d,(86,yy+104,190,yy+134),9,accent); label(d,(101,yy+112),'View profile',10,'white',True)
        label(d,(91,820),'Home       Doctors       Visits       Profile',9,MUTED,True)
    elif page=='profile':
        rr(d,(166,y,254,y+88),44,'#E8F7F4'); label(d,(196,y+21),'M',32,accent,True); y+=101
        label(d,(105,y),'Dr. Maya Rahman',19,NAVY,True); y+=30; label(d,(144,y),'Cardiologist · Rating 4.9',12,accent,True); y+=28
        card(83); yy=y-83+16; label(d,(86,yy),'12 years experience  ·  Rating 4.9',11,NAVY,True); label(d,(86,yy+28),'Board-certified in cardiovascular care.',10,MUTED); y+=3
        label(d,(72,y),'About',15,NAVY,True); y+=27; label(d,(72,y),'Dr. Maya supports preventive heart health',11,INK); label(d,(72,y+20),'and long-term care for adult patients.',11,INK); y+=50
        label(d,(72,y),'Next available',15,NAVY,True); y+=27
        for day in ['Mon, Dec 14 · 9:30 AM','Tue, Dec 15 · 1:00 PM','Thu, Dec 17 · 10:15 AM']:
            rr(d,(70,y,350,y+37),11,'#F1F6FC'); label(d,(84,y+11),day,11,NAVY,True); y+=45
        y+=6; button('Book appointment')
    elif page=='booking':
        label(d,(72,y),'Dr. Maya Rahman',16,NAVY,True); y+=25; label(d,(72,y),'Cardiologist · Consultation $35',11,MUTED); y+=34
        label(d,(72,y),'Choose a date',14,NAVY,True); y+=24
        card(75); yy=y-75+17
        for x,day,num in [(89,'MON','14'),(163,'TUE','15'),(237,'WED','16')]:
            rr(d,(x,yy,x+61,yy+48),12,accent if num=='14' else '#F1F5F9'); label(d,(x+14,yy+7),day,9,'white' if num=='14' else MUTED,True); label(d,(x+23,yy+23),num,12,'white' if num=='14' else NAVY,True)
        y+=2; label(d,(72,y),'Available times',14,NAVY,True); y+=27
        for t1,t2 in [('9:30 AM','10:00 AM'),('10:30 AM','1:00 PM'),('2:00 PM','3:30 PM')]:
            for j,t in enumerate([t1,t2]):
                x=70+j*145; rr(d,(x,y,x+135,y+37),11,'#E8F7F4' if t=='9:30 AM' else '#F3F6FA'); label(d,(x+28,y+11),t,11,accent if t=='9:30 AM' else NAVY,True)
            y+=45
        label(d,(72,y),'Patient name',12,MUTED,True); y+=22; card(45); y-=17; label(d,(86,y),'Ayesha Khan',12,NAVY); y+=51; button('Confirm booking')
    return im

# Render mobile UI screen captures
uni=[('Sign in','login'),('Student home','home'),('Course catalogue','listing'),('Course details','details'),('Registration','registration'),('Success','confirmation')]
med=[('Find care','doctor_home'),('Doctor list','doctors'),('Doctor profile','profile'),('Book a visit','booking'),('Booking confirmed','confirmation')]
imgs={}
for name,key in uni: imgs['uni_'+key]=phone_screen(name,'UNI ENROLL',BLUE,key,'Plan your semester with confidence' if key=='login' else None)
for name,key in med: imgs['med_'+key]=phone_screen(name,'MEDIBOOK',TEAL,key,'Care made easier, every day' if key=='doctor_home' else None)

def montage(items,path,heading,accent):
    # One horizontal row of phone screens: readable and page-sized in Word.
    pad=28; cellw=420; cellh=900; gap=24; titleh=92
    w=pad*2+len(items)*cellw+(len(items)-1)*gap; h=titleh+cellh+48
    out=Image.new('RGB',(w,h),'#F3F7FC'); d=ImageDraw.Draw(out)
    label(d,(pad,19),heading,28,NAVY,True); label(d,(pad,57),'Mobile interface preview · original screen mockups',14,MUTED)
    for i,(cap,key) in enumerate(items):
        x=pad+i*(cellw+gap); y=titleh
        out.paste(imgs[key],(x,y)); label(d,(x,y+cellh+8),f'{i+1:02d}  {cap}',15,accent,True)
    out.save(path)
uni_items=[(n,'uni_'+k) for n,k in uni]
med_items=[(n,'med_'+k) for n,k in med]
montage(uni_items[:3],ASSET/'Uni_Enroll_Screens_1.png','UNI ENROLL  |  Access and discovery',BLUE)
montage(uni_items[3:],ASSET/'Uni_Enroll_Screens_2.png','UNI ENROLL  |  Course and registration',BLUE)
montage(med_items[:3],ASSET/'MediBook_Screens_1.png','MEDIBOOK  |  Discover care',TEAL)
montage(med_items[3:],ASSET/'MediBook_Screens_2.png','MEDIBOOK  |  Appointment booking',TEAL)
# Bar chart
chart=Image.new('RGB',(1150,580),'white'); d=ImageDraw.Draw(chart)
label(d,(45,24),'CUI Connect feature engagement',27,NAVY,True); label(d,(45,62),'Percentage of 500 registered users accessing each feature',15,MUTED)
vals=[('Class Schedule',90),('Attendance',76),('Course Materials',60),('Announcements',50),('Profile',24)]
x0=280; y0=140; barmax=730
for i,(nm,v) in enumerate(vals):
    y=y0+i*78; label(d,(45,y+10),nm,17,INK,True); rr(d,(x0,y,x0+barmax,y+34),15,'#EDF2F8'); rr(d,(x0,y,x0+barmax*v/100,y+34),15,BLUE if i==0 else '#5B8DEF'); label(d,(x0+barmax*v/100+12,y+8),f'{v}%',16,NAVY,True)
chart.save(ASSET/'Engagement_Chart.png')

# Word document helpers
def shade(cell,fill):
    pr=cell._tc.get_or_add_tcPr(); sh=OxmlElement('w:shd'); sh.set(qn('w:fill'),fill.replace('#','')); pr.append(sh)
def margins(cell,top=90,start=110,bottom=90,end=110):
    tc=cell._tc; tcPr=tc.get_or_add_tcPr(); mar=OxmlElement('w:tcMar')
    for m,v in [('top',top),('start',start),('bottom',bottom),('end',end)]:
        e=OxmlElement('w:'+m); e.set(qn('w:w'),str(v)); e.set(qn('w:type'),'dxa'); mar.append(e)
    tcPr.append(mar)
def repeat_header(row):
    trPr=row._tr.get_or_add_trPr(); el=OxmlElement('w:tblHeader'); el.set(qn('w:val'),'true'); trPr.append(el)
def set_cell_text(cell,text,bold=False,color=INK,size=9):
    cell.text=''; p=cell.paragraphs[0]; p.paragraph_format.space_after=Pt(0)
    r=p.add_run(str(text)); r.bold=bold; r.font.name='Aptos'; r.font.size=Pt(size); r.font.color.rgb=RGBColor.from_string(color.replace('#','')); cell.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER; margins(cell)
def table(doc,headers,rows,widths=None):
    t=doc.add_table(rows=1,cols=len(headers)); t.alignment=WD_TABLE_ALIGNMENT.CENTER; t.style='Table Grid'; t.autofit=False
    for i,h in enumerate(headers): set_cell_text(t.rows[0].cells[i],h,True,'FFFFFF',9); shade(t.rows[0].cells[i],NAVY)
    repeat_header(t.rows[0])
    for ri,row in enumerate(rows):
        cells=t.add_row().cells
        for i,val in enumerate(row): set_cell_text(cells[i],val,i==0,INK,8.6); shade(cells[i],'F3F7FC' if ri%2==0 else 'FFFFFF')
    if widths:
        for row in t.rows:
            for i,w in enumerate(widths): row.cells[i].width=Inches(w)
    doc.add_paragraph().paragraph_format.space_after=Pt(1)
    return t
def para(doc,text='',style=None,bold_lead=None):
    p=doc.add_paragraph(style=style); p.paragraph_format.space_after=Pt(5); p.paragraph_format.line_spacing=1.08
    if bold_lead and text.startswith(bold_lead): p.add_run(bold_lead).bold=True; p.add_run(text[len(bold_lead):])
    else:p.add_run(text)
    return p
def heading(doc,text,level=1):
    p=doc.add_paragraph(style=f'Heading {level}'); p.paragraph_format.keep_with_next=True; p.add_run(text); return p
def qa(doc,q,a):
    p=doc.add_paragraph(); p.paragraph_format.space_after=Pt(1); r=p.add_run(q); r.bold=True; r.font.color.rgb=RGBColor.from_string(NAVY[1:]); r.font.size=Pt(10)
    p=doc.add_paragraph(a); p.paragraph_format.left_indent=Inches(.16); p.paragraph_format.space_after=Pt(6); p.paragraph_format.line_spacing=1.08

doc=Document(); sec=doc.sections[0]; sec.top_margin=Inches(.62); sec.bottom_margin=Inches(.62); sec.left_margin=Inches(.72); sec.right_margin=Inches(.72)
styles=doc.styles
styles['Normal'].font.name='Aptos'; styles['Normal'].font.size=Pt(9.5); styles['Normal'].font.color.rgb=RGBColor.from_string(INK[1:]); styles['Normal'].paragraph_format.space_after=Pt(5)
for n,size,col in [('Title',30,NAVY),('Heading 1',19,NAVY),('Heading 2',13,BLUE),('Heading 3',10,TEAL)]:
    st=styles[n]; st.font.name='Aptos Display'; st.font.size=Pt(size); st.font.bold=True; st.font.color.rgb=RGBColor.from_string(col[1:]); st.paragraph_format.space_before=Pt(9); st.paragraph_format.space_after=Pt(5)
# header/footer
header=sec.header.paragraphs[0]; header.alignment=WD_ALIGN_PARAGRAPH.RIGHT; r=header.add_run('HCI LAB 11  •  ANALYTICS AND A/B TESTING'); r.bold=True; r.font.size=Pt(8); r.font.color.rgb=RGBColor.from_string(MUTED[1:])
footer=sec.footer.paragraphs[0]; footer.alignment=WD_ALIGN_PARAGRAPH.CENTER; r=footer.add_run('Human Computer Interaction  |  Lab Report     •     '); r.font.size=Pt(8); r.font.color.rgb=RGBColor.from_string(MUTED[1:])
fld=OxmlElement('w:fldSimple'); fld.set(qn('w:instr'),'PAGE'); footer._p.append(fld)
# Cover
p=doc.add_paragraph(); p.paragraph_format.space_before=Pt(70); p.alignment=WD_ALIGN_PARAGRAPH.LEFT
r=p.add_run('HCI LAB 11'); r.bold=True; r.font.size=Pt(14); r.font.color.rgb=RGBColor.from_string(BLUE[1:])
p=doc.add_paragraph(style='Title'); p.paragraph_format.space_before=Pt(10); p.add_run('Analytics and A/B Testing')
para(doc,'Completed analysis, engagement findings, experiment comparison, and mobile UI prototype screens for the Shop Smart, CUI Connect, Uni Enroll, and MediBook scenarios.')
p=doc.add_paragraph(); p.paragraph_format.space_before=Pt(24); r=p.add_run('LAB REPORT'); r.bold=True; r.font.size=Pt(10); r.font.color.rgb=RGBColor.from_string(TEAL[1:])
for s in ['Course: Human Computer Interaction','Student: ______________________________','Registration No.: _____________________','Section: __________    Date: __________']:
    para(doc,s)
para(doc,'The prototype screens in this report are original visual mockups prepared for the lab. Participant results are left blank for genuine testing.',None)
doc.add_page_break()

heading(doc,'Task 1  |  Website Analytics',1)
para(doc,'Shop Smart recorded 2,000 total visits, 1,500 unique visitors, 6,000 page views, 300 purchases, 500 add-to-cart events, and 400 visitors who left without interacting. The calculations below use total visitors as the common denominator where the worksheet requests visitor-based rates.')
table(doc,['Metric','Purpose','Formula','Result'],[
('Pages per visitor','Shows average browsing depth.','6,000 page views ÷ 2,000 visitors','3.0 pages / visitor'),
('Purchase conversion','Share of visitors who purchased.','300 purchases ÷ 2,000 visitors × 100','15%'),
('Add-to-cart rate','Share of visitors who added an item.','500 add-to-cart events ÷ 2,000 visitors × 100','25%'),
('Bounce rate (proxy)','Share who left without interaction.','400 non-interacting visitors ÷ 2,000 visitors × 100','20%')], [1.2,1.65,2.3,1.05])
para(doc,'Interpretation: One in four visitors added an item and 15% purchased. The 10 percentage point gap between those rates suggests a possible checkout drop-off, so the cart-to-purchase journey deserves review. Bounce rate is estimated from the supplied “left without interaction” count; standard bounce calculations use sessions, which the scenario does not provide.')
heading(doc,'Answers',2)
qa(doc,'1. What is website analytics?','The collection and analysis of website interaction data, such as visits, page views, clicks, and purchases, to understand how a site is used.')
qa(doc,'2. Why is analytics important in HCI?','It gives measurable evidence about user behavior and helps designers locate friction, compare alternatives, and prioritize changes that improve usability and task success.')
qa(doc,'3. Difference between page views and unique visitors?','A page view counts each page load, including repeat views by the same person. A unique visitor is a deduplicated person or browser during the selected period.')
qa(doc,'4. What is conversion rate?','The percentage of a defined audience that completes a target action. Here, purchase conversion is purchases divided by visitors, multiplied by 100.')
qa(doc,'5. How can analytics identify usability problems?','Unusual exits, repeated searches, low completion, or a sharp drop between funnel steps can point to confusing content, weak feedback, or difficult controls. Follow-up observation helps confirm the cause.')
heading(doc,'Performance priorities and improvements',2)
para(doc,'Track purchase conversion and checkout completion as outcome measures; use add-to-cart rate, bounce proxy, and pages per visitor as diagnostic measures. Review checkout errors and payment steps, clarify shipping and total cost before checkout, improve product comparison, and test changes against the current experience.')

doc.add_page_break(); heading(doc,'Task 2  |  User Engagement',1)
para(doc,'CUI Connect has 500 registered users. Engagement percentages use the worksheet formula: feature users divided by all registered users, multiplied by 100. Feature counts can overlap because one student may use several features.')
table(doc,['Feature','Users','Calculation','Engagement'],[
('Class Schedule','450','450 ÷ 500 × 100','90%'),('Attendance','380','380 ÷ 500 × 100','76%'),('Course Materials','300','300 ÷ 500 × 100','60%'),('Announcements','250','250 ÷ 500 × 100','50%'),('Profile','120','120 ÷ 500 × 100','24%')],[1.45,.8,2.3,1.35])
doc.add_picture(str(ASSET/'Engagement_Chart.png'),width=Inches(6.55)); doc.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
para(doc,'Class Schedule has the highest engagement (90%); Profile has the lowest (24%). Low profile use may be expected if students only need it occasionally, or may indicate that profile tasks are hard to find or offer limited value. Validate with interviews and task observation before redesigning.')
heading(doc,'Answers and design response',2)
qa(doc,'1. What is user engagement?','The extent to which people use and interact with an application or its features over a defined period.')
qa(doc,'2. Why analyze user behavior in HCI?','To understand whether features support real tasks, identify unmet needs and friction, and guide evidence-based design improvements.')
qa(doc,'3. Which feature has the highest engagement?','Class Schedule at 90% (450 of 500 registered users).')
qa(doc,'4. Possible reasons for low engagement?','The feature may be infrequently needed, difficult to discover, unclear, or less useful than alternatives. The count alone cannot distinguish these explanations.')
qa(doc,'5. How can engagement data improve design?','It helps teams prioritize discovery and usability checks, then compare usage and task success after a change. Low use should trigger investigation rather than automatic removal.')
para(doc,'Suggested improvements: keep the frequently used schedule and attendance actions easy to reach; link course materials from each course page; make announcements filterable and timely; and inspect profile tasks (such as editing contact details) for discoverability and value.')

doc.add_page_break(); heading(doc,'Task 3  |  A/B Testing',1)
para(doc,'Both variants received 200 users. Version B produced more cart clicks and purchases. The rates are calculated per assigned user, as specified in the lab worksheet.')
table(doc,['Metric','Version A','Version B','Difference'],[
('Add-to-cart rate','40 ÷ 200 = 20%','60 ÷ 200 = 30%','+10 percentage points (+50% relative)'),
('Purchase conversion','20 ÷ 200 = 10%','36 ÷ 200 = 18%','+8 percentage points (+80% relative)'),
('Overall performance','Baseline','Higher on both outcomes','B leads descriptively')],[1.55,1.55,1.55,2.0])
heading(doc,'Answers',2)
qa(doc,'1. What is A/B testing?','A controlled comparison in which users are assigned to two versions of an experience and outcome measures are compared.')
qa(doc,'2. Main difference between versions?','Version A has a small Add to Cart button; Version B has a larger, more visible button.')
qa(doc,'3. Independent variable?','The product page version, specifically the Add to Cart button presentation.')
qa(doc,'4. Dependent variables?','Add-to-cart clicks and completed purchases, reported as rates per assigned user.')
qa(doc,'5. Why similar user groups?','Comparable groups reduce the chance that differences in audience composition, timing, or context explain the outcome instead of the design.')
qa(doc,'6. Recommendation?','Choose Version B for a follow-up or rollout decision because it leads by 10 points in add-to-cart rate and 8 points in purchase conversion. Treat the result as descriptive: the worksheet gives no duration, randomization details, or statistical uncertainty, so a larger, properly randomized test should confirm the effect.')

doc.add_page_break(); heading(doc,'Task 4  |  Uni Enroll Prototype',1)
para(doc,'Uni Enroll helps students browse courses and register for a semester. The screen set covers sign-in, discovery, course comparison, course details, registration review, and success feedback. It uses a consistent blue palette, readable labels, availability cues, and a persistent navigation bar.')
doc.add_picture(str(ASSET/'Uni_Enroll_Screens_1.png'),width=Inches(6.55)); doc.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
doc.add_page_break(); doc.add_picture(str(ASSET/'Uni_Enroll_Screens_2.png'),width=Inches(6.55)); doc.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
doc.add_page_break(); heading(doc,'Screen and interaction map',2)
table(doc,['Screen','Key content','Prototype action'],[
('Login / Registration','Student email or ID, password, create account, forgot password.','Log in → Home'),
('Home','Welcome, search, categories, recommendations, semester, bottom navigation.','Search or Courses → Catalogue'),
('Course listing','Three courses, codes, instructor, credits, time, availability.','Course card / Details → Course Details'),
('Course details','Instructor, description, schedule, prerequisites, credits.','Register now → Registration'),
('Course registration','Student ID, selected course, semester, schedule review.','Confirm → Confirmation overlay'),
('Confirmation','Success status, course, schedule, registration reference.','View registrations / Home')],[1.25,3.25,2.15])
para(doc,'Prototype flow: Login → Home → Course listing → Course details → Course registration → Confirmation. Bottom navigation returns to Home, Courses, My Registration, or Profile. Use a short dissolve transition and preserve the selected course across the registration step.')
heading(doc,'Design requirements applied',2)
para(doc,'Consistency: same blue action color, card radius, typography, and spacing. Visual hierarchy: course name and primary action are prominent. Usability: search and categories support browsing; each course exposes schedule and availability before selection. Accessibility: high contrast, explicit labels, and text status indicators. Feedback: confirmation screen acknowledges completion and displays a registration reference.')
heading(doc,'Prototype testing',2)
para(doc,'The participant test has not been performed. Record actual observations for three participants after they attempt: log in, find a Computer Science course, review details, and complete registration. Do not fill these cells with estimates.')
table(doc,['Participant','Completion time','Errors','Difficulties observed'],[
('Participant 1','________________','________','________________________________'),('Participant 2','________________','________','________________________________'),('Participant 3','________________','________','________________________________')],[1.15,1.3,.85,3.15])
heading(doc,'Evaluation questions for the test',2)
for q,a in [
('1. Was the process easy to understand?','Pending participant feedback. Ask participants to rate ease and explain the point that felt unclear.'),
('2. Which screen was most difficult?','Pending observation. Record the screen where participants pause, backtrack, or ask for help.'),
('3. Did participants face registration problems?','Pending observation. Note any selection, schedule, or confirmation errors.'),
('4. Which UI elements helped?','Ask which labels, availability cues, search controls, or feedback made the next step clear.'),
('5. What improvements follow?','Prioritize repeated issues across participants; retest the revised flow.')]: qa(doc,q,a)
para(doc,'Submission note: these are prototype screens and a test-ready report. A shareable Figma project URL and real participant results can only be added after the design is built in a Figma account and sessions are conducted.')

doc.add_page_break(); heading(doc,'Task 5  |  MediBook Prototype',1)
para(doc,'MediBook supports a patient journey from finding a specialty through selecting a doctor and confirming an appointment. The teal palette, doctor identity cards, availability choices, and clear confirmation feedback carry through the screens.')
doc.add_picture(str(ASSET/'MediBook_Screens_1.png'),width=Inches(6.55)); doc.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
doc.add_page_break(); doc.add_picture(str(ASSET/'MediBook_Screens_2.png'),width=Inches(6.55)); doc.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
doc.add_page_break(); heading(doc,'Screen and interaction map',2)
table(doc,['Screen','Key content','Prototype action'],[
('Home','Search, Dentist / Cardiologist / Dermatologist categories, featured doctors, bottom navigation.','Choose a specialty or Browse doctors → Listing'),
('Doctor listing','Three doctor cards with specialty, photo placeholder, rating, fee.','View profile → Doctor Profile'),
('Doctor profile','Experience, rating, introduction, available days.','Book appointment → Booking'),
('Appointment booking','Date, available time slots, patient name.','Confirm booking → Confirmation'),
('Confirmation','Booking success and selected appointment summary.','Appointments / Home')],[1.25,3.25,2.15])
para(doc,'Prototype flow: Home → Doctor listing → Doctor profile → Appointment booking → Booking confirmation. The confirmation screen summarizes the selected visit. Bottom navigation supports Home, Doctors, Appointments, and Profile.')
heading(doc,'Design requirements applied',2)
para(doc,'The screens keep component styling consistent, make doctor identity and booking actions prominent, and expose dates and time slots before confirmation. Profile placeholders are labeled as placeholders; in a production design, use licensed or consented imagery. Patient name and appointment details should be checked on the final confirmation step.')
heading(doc,'Summary',1)
para(doc,'The report completes the supplied metric calculations, answers the written questions, compares both A/B variants, and provides screen mockups plus interaction maps for both prototype scenarios. Task 4 participant observations remain open for actual testing; Figma share links are not included because no Figma project was created.')

out=ROOT/'HCI_Lab_11_Final.docx'; doc.save(out)
print('CREATED',out)
print('SCREENSHOTS',ASSET/'Uni_Enroll_Screens_1.png',ASSET/'MediBook_Screens_1.png')
