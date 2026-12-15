import os,json,textwrap
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from docx import Document
from docx.shared import Inches,Pt,RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
BASE=Path(__file__).parent; R=json.loads((BASE/'results.json').read_text())
# Code cell screenshot builder
fonts=[r'C:\Windows\Fonts\consola.ttf',r'C:\Windows\Fonts\lucon.ttf']
def font(size,bold=False):
    if bold and os.path.exists(r'C:\Windows\Fonts\consolab.ttf'): return ImageFont.truetype(r'C:\Windows\Fonts\consolab.ttf',size)
    return ImageFont.truetype(fonts[0] if os.path.exists(fonts[0]) else fonts[1],size)
def code_card(name,code):
    lines=[]
    for raw in textwrap.dedent(code).strip('\n').splitlines(): lines += textwrap.wrap(raw,100,replace_whitespace=False,drop_whitespace=False) or ['']
    W=1400; lh=27; H=88+lh*len(lines)+20
    im=Image.new('RGB',(W,H),'#111827'); d=ImageDraw.Draw(im)
    d.rounded_rectangle((0,0,W-1,H-1),radius=16,fill='#111827',outline='#334155',width=2)
    d.rectangle((0,0,W,55),fill='#1f2937');
    for i,c in enumerate(['#ff6b6b','#f6c453','#55c98a']): d.ellipse((22+i*25,18,34+i*25,30),fill=c)
    d.text((120,14),name,font=font(23,True),fill='#e5e7eb')
    for i,line in enumerate(lines):
        y=72+i*lh; d.text((22,y),str(i+1).rjust(2),font=font(16),fill='#64748b'); d.text((70,y),line,font=font(16),fill='#e5e7eb')
    out=BASE/(name.replace(' ','_')+'.png'); im.save(out); return out
code1='''# Task 1: parameters for FlexibleFCN([8, 8, 4])
# Linear layer count = in_features * out_features + out_features
# 2 -> 8:  2*8 + 8 = 24
# 8 -> 8:  8*8 + 8 = 72
# 8 -> 4:  8*4 + 4 = 36
# 4 -> 2:  4*2 + 2 = 10
# Total = 142 parameters
check = FlexibleFCN([8, 8, 4])
print(count_parameters(check))  # 142
for sizes in [[4], [16], [64], [8,8], [8,8,8,8], [32,32]]:
    print(sizes, count_parameters(FlexibleFCN(sizes)))'''
code2='''# Tasks 2 and 3: control one variable at a time
width_results, depth_results = {}, {}
for w in [1, 2, 4, 8, 16, 64]:
    torch.manual_seed(SEED)
    model = FlexibleFCN([w])
    width_results[w] = (model, train_model(model, X_train, y_train, X_test, y_test))
for depth in [0, 1, 2, 3, 4]:
    torch.manual_seed(SEED)
    model = FlexibleFCN([8] * depth)
    depth_results[depth] = (model, train_model(model, X_train, y_train, X_test, y_test))
# Plot the decision boundaries and loss_history for each run.'''
code3='''# Task 4: remove ReLU, keeping the same layer widths
class LinearOnlyFCN(nn.Module):
    def __init__(self, hidden_sizes):
        super().__init__()
        layers, n = [], 2
        for width in hidden_sizes:
            layers.append(nn.Linear(n, width))  # no activation here
            n = width
        layers.append(nn.Linear(n, 2))
        self.net = nn.Sequential(*layers)
    def forward(self, x):
        return self.net(x)

# Compare the two 3-layer models with identical parameter counts.
linear = LinearOnlyFCN([16,16,16])
nonlinear = FlexibleFCN([16,16,16])'''
code4='''# Task 5: compare size, accuracy, and training cost
candidates = [[4], [8], [16], [4,4], [8,8], [16,16],
              [32,32], [8,8,8], [16,16,16], [32,32,32]]
summary = []
for arch in candidates:
    torch.manual_seed(SEED)
    model = FlexibleFCN(arch)
    res = train_model(model, X_train, y_train, X_test, y_test)
    summary.append((arch, res['params'], res['test_acc'], res['time']))
good = [row for row in summary if row[2] >= 0.95]
smallest = min(good, key=lambda row: row[1])
print('Smallest good network:', smallest)'''
code5='''# Task 6: train on only 40 points, evaluate on all 160 test points
X_small, y_small = X_train[:40], y_train[:40]
models = {}
for arch in [[4], [128,128,128]]:
    torch.manual_seed(SEED)
    model = FlexibleFCN(arch)
    res = train_model(model, X_small, y_small, X_test, y_test, epochs=1500)
    gap = res['train_acc'] - res['test_acc']
    models[str(arch)] = (model, res, gap)
    print(arch, res['train_acc'], res['test_acc'], gap)'''
cards=[code_card('Task 1 parameter count',code1),code_card('Tasks 2 and 3 experiments',code2),code_card('Task 4 activation comparison',code3),code_card('Task 5 smallest model search',code4),code_card('Task 6 overfitting experiment',code5)]
full_codes = [
'''# Task 1: compute and verify parameters
# Linear layer parameters = input * output + output biases
# 2 -> 8: 24 | 8 -> 8: 72 | 8 -> 4: 36 | 4 -> 2: 10
print("By hand total:", 24 + 72 + 36 + 10)  # 142
check = FlexibleFCN([8, 8, 4])
print("PyTorch total:", count_parameters(check))
architectures = [[4], [16], [64], [8, 8], [8, 8, 8, 8], [32, 32]]
for hs in architectures:
    print(hs, count_parameters(FlexibleFCN(hs)))''',
'''# Task 2: vary width; train, tabulate, and plot boundaries
widths = [1, 2, 4, 8, 16, 64]
width_results = {}
for w in widths:
    torch.manual_seed(SEED)
    model = FlexibleFCN([w])
    res = train_model(model, X_train, y_train, X_test, y_test)
    width_results[w] = (model, res)
print(f"{'width':>6} {'params':>7} {'train':>8} {'test':>8} {'time':>8}")
for w, (m, r) in width_results.items():
    print(f"{w:>6} {r['params']:>7} {r['train_acc']:>8.3f} {r['test_acc']:>8.3f} {r['time']:>8.2f}")
fig, axes = plt.subplots(2, 3, figsize=(12, 8))
for ax, (w, (m, r)) in zip(axes.ravel(), width_results.items()):
    plot_decision_boundary(m, X_test.numpy(), y_test.numpy(), ax,
                           f"1 layer, width {w}; test={r['test_acc']:.3f}")
plt.tight_layout(); plt.show()''',
'''# Task 3: vary depth at a fixed hidden width of 8
from collections import OrderedDict
depths = [0, 1, 2, 3, 4]
depth_results = OrderedDict()
for d in depths:
    torch.manual_seed(SEED)
    model = FlexibleFCN([8] * d)
    depth_results[d] = (model, train_model(model, X_train, y_train, X_test, y_test))
print("depth params train_acc test_acc time_s")
for d, (m, r) in depth_results.items():
    print(d, r['params'], f"{r['train_acc']:.3f}", f"{r['test_acc']:.3f}", f"{r['time']:.2f}")
fig, axes = plt.subplots(1, 5, figsize=(14, 3.4))
for ax, (d, (m, r)) in zip(axes, depth_results.items()):
    plot_decision_boundary(m, X_test.numpy(), y_test.numpy(), ax,
                           f"depth {d}; test={r['test_acc']:.3f}")
plt.tight_layout(); plt.show()
for d, (_, r) in depth_results.items():
    plt.plot(r['loss_history'], label=f"{d} hidden layers")
plt.xlabel("Epoch"); plt.ylabel("Training loss"); plt.legend(); plt.show()''',
'''# Task 4: compare a linear-only network with ReLU network
class LinearOnlyFCN(nn.Module):
    def __init__(self, hidden_sizes):
        super().__init__(); layers = []; n = 2
        for width in hidden_sizes:
            layers.append(nn.Linear(n, width)); n = width
        layers.append(nn.Linear(n, 2)); self.net = nn.Sequential(*layers)
    def forward(self, x): return self.net(x)
torch.manual_seed(SEED); linear = LinearOnlyFCN([16, 16, 16])
r_linear = train_model(linear, X_train, y_train, X_test, y_test)
torch.manual_seed(SEED); nonlinear = FlexibleFCN([16, 16, 16])
r_relu = train_model(nonlinear, X_train, y_train, X_test, y_test)
print("test accuracy:", r_linear['test_acc'], r_relu['test_acc'])
fig, axes = plt.subplots(1, 2, figsize=(9, 4))
plot_decision_boundary(linear, X_test.numpy(), y_test.numpy(), axes[0], "No ReLU")
plot_decision_boundary(nonlinear, X_test.numpy(), y_test.numpy(), axes[1], "With ReLU")
plt.tight_layout(); plt.show()''',
'''# Task 5: search architectures and plot accuracy against cost
candidates = [[4], [8], [16], [4, 4], [8, 8], [16, 16],
              [32, 32], [8, 8, 8], [16, 16, 16], [32, 32, 32]]
summary = []
for arch in candidates:
    torch.manual_seed(SEED); model = FlexibleFCN(arch)
    r = train_model(model, X_train, y_train, X_test, y_test)
    summary.append((arch, r['params'], r['test_acc'], r['time']))
fig, axes = plt.subplots(1, 2, figsize=(10, 4))
for arch, params, acc, secs in summary:
    axes[0].scatter(params, acc); axes[0].annotate(str(arch), (params, acc), fontsize=7)
    axes[1].scatter(secs, acc); axes[1].annotate(str(arch), (secs, acc), fontsize=7)
axes[0].set(xlabel="Parameters", ylabel="Test accuracy")
axes[1].set(xlabel="Training time (s)", ylabel="Test accuracy")
for ax in axes: ax.axhline(.95, color="red", linestyle="--"); ax.grid(alpha=.2)
plt.tight_layout(); plt.show()
good = [row for row in summary if row[2] >= .95]
print("Smallest network at 95%:", min(good, key=lambda row: row[1]))''',
'''# Task 6: compare a small and large model using 40 training points
X_small, y_small = X_train[:40], y_train[:40]
overfit_results = {}
for arch in [[4], [128, 128, 128]]:
    torch.manual_seed(SEED); model = FlexibleFCN(arch)
    r = train_model(model, X_small, y_small, X_test, y_test, epochs=1500)
    gap = r['train_acc'] - r['test_acc']
    overfit_results[str(arch)] = (model, r)
    print(arch, "train", r['train_acc'], "test", r['test_acc'], "gap", gap)
fig, axes = plt.subplots(1, 2, figsize=(9, 4))
for ax, (name, (m, r)) in zip(axes, overfit_results.items()):
    plot_decision_boundary(m, X_small.numpy(), y_small.numpy(), ax,
                           f"{name}; test={r['test_acc']:.3f}")
plt.tight_layout(); plt.show()'''
]
full_cards = [code_card(f"Complete Task {i+1} code", code) for i, code in enumerate(full_codes)]

# Document setup
D=Document(); sec=D.sections[0]; sec.top_margin=Inches(.7); sec.bottom_margin=Inches(.65); sec.left_margin=Inches(.8); sec.right_margin=Inches(.8)
styles=D.styles; styles['Normal'].font.name='Aptos'; styles['Normal'].font.size=Pt(10); styles['Normal'].font.color.rgb=RGBColor(40,48,60)
for sn in ['Title','Heading 1','Heading 2','Heading 3']:
    styles[sn].font.name='Aptos Display'; styles[sn].font.color.rgb=RGBColor(20,31,48)
styles['Heading 1'].font.size=Pt(20); styles['Heading 1'].font.bold=True; styles['Heading 2'].font.size=Pt(14); styles['Heading 2'].font.bold=True
# Remove built-in paragraph rules from the document title style.
for style_name in ['Title','Heading 1','Heading 2','Heading 3']:
    ppr=styles[style_name]._element.get_or_add_pPr()
    border=ppr.find(qn('w:pBdr'))
    if border is not None: ppr.remove(border)
# Header footer
header=sec.header.paragraphs[0]; header.text='PYTORCH LAB  |  FULLY CONNECTED NETWORKS'; header.style='Caption'; header.alignment=WD_ALIGN_PARAGRAPH.RIGHT
for run in header.runs: run.font.color.rgb=RGBColor(55,65,81)
footer=sec.footer.paragraphs[0]; footer.alignment=WD_ALIGN_PARAGRAPH.CENTER
r=footer.add_run('Muhammad Hamza   •   Sp24-Bcs-182     |     Page '); r.font.size=Pt(8); r.font.color.rgb=RGBColor(100,110,125)
fld=OxmlElement('w:fldSimple'); fld.set(qn('w:instr'),'PAGE'); footer._p.append(fld)
def shade(cell,color):
    tcPr=cell._tc.get_or_add_tcPr(); shd=OxmlElement('w:shd'); shd.set(qn('w:fill'),color); tcPr.append(shd)
def table(headers,rows,widths=None):
    t=D.add_table(rows=1,cols=len(headers)); t.alignment=WD_TABLE_ALIGNMENT.CENTER; t.style='Light Shading Accent 1'
    for i,h in enumerate(headers):
        c=t.rows[0].cells[i]; c.text=str(h); shade(c,'17365D');
        for rr in c.paragraphs[0].runs: rr.font.bold=True; rr.font.color.rgb=RGBColor(255,255,255); rr.font.size=Pt(9)
    for ri,row in enumerate(rows):
        cells=t.add_row().cells
        for i,v in enumerate(row):
            cells[i].text=str(v); cells[i].vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
            for p in cells[i].paragraphs:
                for rr in p.runs: rr.font.size=Pt(8.5)
            if ri%2==1: shade(cells[i],'F0F4F8')
    D.add_paragraph().paragraph_format.space_after=Pt(2)
    return t
def heading(text,level=1):
    p=D.add_heading(text,level=level)
    if level==1: p.paragraph_format.page_break_before=True
    return p
def add_code(i,width=6.7):
    p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run().add_picture(str(cards[i]),width=Inches(width))
def fig(name,caption,width=6.4):
    p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run().add_picture(str(BASE/name),width=Inches(width))
    c=D.add_paragraph(caption,style='Caption'); c.alignment=WD_ALIGN_PARAGRAPH.CENTER
    for run in c.runs: run.font.color.rgb=RGBColor(85,96,110)
# Cover
p=D.add_paragraph(); p.paragraph_format.space_before=Pt(75); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
r=p.add_run('LAB REPORT'); r.bold=True; r.font.size=Pt(13); r.font.color.rgb=RGBColor(30,115,170)
p=D.add_paragraph(style='Title'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(16)
r=p.add_run('Fully Connected Neural Networks'); r.font.size=Pt(31); r.font.bold=True
ppr=p._p.get_or_add_pPr(); border=ppr.find(qn('w:pBdr'))
if border is not None: ppr.remove(border)
p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; r=p.add_run('PyTorch experiments with width, depth, and decision boundaries'); r.font.size=Pt(13); r.font.color.rgb=RGBColor(95,106,120)
D.add_paragraph('\n')
table(['Student','Registration Number','Course Work'],[['Muhammad Hamza','Sp24-Bcs-182','Machine Learning Lab']])
p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(22); r=p.add_run('Purpose'); r.bold=True; r.font.size=Pt(12)
p=D.add_paragraph('Build and train fully connected classifiers for a two-spiral dataset, then compare how width, depth, and ReLU activation affect accuracy, learned decision boundaries, training cost, and overfitting. With the fixed random seed and split used here, a three-hidden-layer network of width 8 is the smallest tested candidate to exceed 95% test accuracy.'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
fig('dataset.png','Figure 1. The training split contains two interleaved classes that a straight line cannot separate.',4.2)

# Overview & setup
heading('Overview and experimental setup',level=1)
D.add_paragraph('A fully connected neural network applies a learned affine transformation at each Linear layer. ReLU activations between hidden layers let the network combine those transformations into curved, piecewise-linear decision boundaries. The experiments use 800 noisy spiral points, split into 640 training and 160 test samples; the test split is held out during training.')
table(['Setting','Value'],[['Dataset','Two interleaved spirals; 400 samples per class'],['Split','80% train (640), 20% test (160)'],['Seed','42 for model initialization and split'],['Optimizer','Adam, learning rate 0.01'],['Loss','CrossEntropyLoss'],['Training','Full-batch, 1,000 epochs (Task 6: 1,500)'],['Compute','CPU; times vary by computer']])
heading('How the network learns',level=2)
D.add_paragraph('Each epoch performs a forward pass, calculates cross-entropy loss, clears old gradients, backpropagates the loss, and updates the weights with Adam. Accuracy is the fraction of samples whose predicted class matches the label. A decision-boundary plot colors the plane by the network’s predicted class and overlays the observed data points.')
heading('Task 1  |  Count the parameters',level=1)
D.add_paragraph('For each Linear layer, the learnable count is (input features × output features) + one bias per output neuron. For FlexibleFCN([8, 8, 4]), this gives 24 + 72 + 36 + 10 = 142 parameters. The PyTorch counter confirms the hand calculation.')
add_code(0)
table(['Architecture','Parameters'],[[str(k),v] for k,v in R['params_task1'].items()])
D.add_paragraph('Increasing a layer’s width creates more weights on its incoming and outgoing connections. Adding another layer adds a new matrix and bias vector. When widths are doubled across adjacent hidden layers, connection counts can grow roughly quadratically; for a single hidden layer with fixed input/output sizes, the count grows linearly with width.')
# width
heading('Task 2  |  Effect of width',level=1)
D.add_paragraph('Depth stays at one hidden layer while width varies from 1 to 64 neurons. The held-out accuracy improves with width in this run. The very narrow networks can represent only a few linear regions, so their boundaries are too simple to follow both spiral arms.')
add_code(1)
rows=[]
for w,v in R['width'].items(): rows.append([w,v['params'],f"{v['train']*100:.1f}%",f"{v['test']*100:.1f}%",f"{v['time']:.2f}"])
table(['Width','Parameters','Train accuracy','Test accuracy','Time (s)'],rows)
fig('width_boundaries.png','Figure 2. One hidden layer with increasing width. More neurons allow a more detailed boundary.',5.2)
D.add_paragraph(f"At width 64, test accuracy reaches {R['width']['64']['test']*100:.2f}% in this run, while widths 16 and below remain under 92%. Training time increases overall from about 2 seconds to about 4 seconds. The jump from 16 to 64 is useful here; beyond that, further gains should be checked against the extra cost because accuracy is already near its ceiling.")
# depth
heading('Task 3  |  Effect of depth',level=1)
D.add_paragraph('The hidden-layer width is fixed at 8, while depth ranges from zero through four. Zero hidden layers is a single linear classifier, which cannot trace a spiral. More layers compose additional nonlinear regions, but this controlled run shows depth does not improve accuracy in a perfectly monotonic way.')
rows=[]
for d,v in R['depth'].items(): rows.append([d,v['params'],f"{v['train']*100:.1f}%",f"{v['test']*100:.1f}%",f"{v['time']:.2f}",f"{v['loss_end']:.3f}"])
table(['Hidden layers','Parameters','Train acc.','Test acc.','Time (s)','Final loss'],rows)
fig('depth_boundaries.png','Figure 3. Decision boundaries for depths zero to four, with eight neurons per hidden layer.',6.5)
fig('depth_loss.png','Figure 4. Training loss over 1,000 epochs for each depth.',5.8)
D.add_paragraph('The zero-hidden-layer model reaches only 68.75% test accuracy and its boundary remains straight. Three hidden layers reach 99.38% test accuracy in this run; four layers reach 93.75%. Training time rises from about 2.4 seconds at depth zero to 4.3 seconds at depth four. Depth can help a network express the pattern, but optimization, initialization, and the selected width also matter; adding layers alone does not guarantee a better result. The shallow boundaries are simpler, while the successful deeper model follows the interleaved spiral structure more closely.')
# activation
heading('Task 4  |  Remove the activation function',level=1)
D.add_paragraph('Both models have three hidden layers of 16 neurons and 626 learnable parameters. Without ReLU, a stack of Linear layers is still equivalent to one Linear transformation, so it cannot create the nonlinear boundary needed by the spiral dataset.')
add_code(2)
table(['Model','Parameters','Train accuracy','Test accuracy'],[['Linear layers only',R['activation']['linear']['params'],f"{R['activation']['linear']['train']*100:.2f}%",f"{R['activation']['linear']['test']*100:.2f}%"],['Linear + ReLU',R['activation']['relu']['params'],f"{R['activation']['relu']['train']*100:.2f}%",f"{R['activation']['relu']['test']*100:.2f}%"]])
fig('activation_compare.png','Figure 5. ReLU lets the network bend its boundary to separate the spiral arms.',6.2)
D.add_paragraph('The no-ReLU model remains close to a straight separator and performs similarly to the zero-hidden-layer model. ReLU is what makes the sequence of affine layers nonlinear; equal parameter counts do not imply equal expressive power.')
# candidates
heading('Task 5  |  Smallest network with strong accuracy',level=1)
D.add_paragraph('Ten candidate architectures were trained using the same seed and 1,000-epoch settings. The following table reports parameter count, held-out accuracy, and training time so the accuracy target can be compared with model cost.')
add_code(3)
rows=[]
for x in R['candidates']: rows.append([str(x['arch']),x['params'],f"{x['test_acc']*100:.2f}%",f"{x['time']:.2f}"])
table(['Hidden widths','Parameters','Test accuracy','Time (s)'],rows)
fig('candidate_tradeoffs.png','Figure 6. Test accuracy against parameter count and training time. Dashed line marks 95%.',6.5)
s=R['smallest_good']; D.add_paragraph(f"The smallest tested model meeting the 95% requirement is {s['arch']} with {s['params']} parameters and {s['test_acc']*100:.2f}% test accuracy. Bigger is not always better: [16, 16], [32, 32], [8, 8, 8], [16, 16, 16], and [32, 32, 32] all reached 99.38% test accuracy here, while their sizes and costs differ substantially. The smallest successful candidate is therefore a more efficient choice for this dataset and run.")
# overfit
heading('Task 6  |  Overfitting with limited data',level=1)
D.add_paragraph('Only the first 40 training samples are used for fitting; evaluation still uses the complete 160-sample test split. The large network has 33,666 parameters and can memorize the tiny training subset.')
add_code(4)
rows=[]
for label,v in R['overfit'].items(): rows.append([label,'[4]' if label=='small' else '[128, 128, 128]',v['params'],f"{v['train']*100:.2f}%",f"{v['test']*100:.2f}%",f"{v['gap']*100:.2f} pp"])
table(['Model','Architecture','Parameters','Train acc.','Test acc.','Gap'],rows)
fig('overfit_boundaries.png','Figure 7. The large model’s boundary bends around the sparse 40-point sample.',6.3)
D.add_paragraph('The large network reaches 100% training accuracy but only 76.88% test accuracy, leaving a 23.12 percentage-point gap. The small model reaches 75.00% train and 73.12% test accuracy, with a 1.88-point gap. The large boundary is more intricate around individual observations, a sign it is fitting the limited sample rather than only learning a smooth general pattern. Model size alone does not ensure better generalization.')
# reflection
heading('Final reflection',level=1)
D.add_paragraph('Increasing width or depth gives a fully connected network more ways to form a curved decision boundary, which is necessary for separating the two spiral classes. In the width experiment, a single hidden layer with 64 neurons achieved 99.38% test accuracy, while narrower versions could not follow the arms as closely. Depth also helped in this run: three hidden layers of eight neurons reached 99.38%, although four layers did not improve on that result. Larger models took somewhat longer to train, and adding capacity did not guarantee better accuracy in every experiment. When the largest network trained on only 40 examples, it reached perfect training accuracy but had a much lower test score, showing how excess capacity can increase overfitting risk.')
heading('Key takeaways',level=2)
table(['Concept','What the experiment showed'],[['Width','More neurons support more detailed boundaries; accuracy eventually saturates.'],['Depth','Composed nonlinear layers can model complex shapes; deeper is not automatically better.'],['ReLU','Activation is essential; without it, stacked linear layers remain linear.'],['Generalization','A model can memorize a tiny training sample and still perform poorly on unseen data.']])
D.add_paragraph('Reproducibility note: the split and model seeds were fixed at 42. Training time is hardware-dependent, and small accuracy differences may vary across software versions or devices.',style='Caption')
heading('Appendix Complete task code', level=1)
D.add_paragraph('The following notebook code cells complete each graded coding task. They use the dataset, FlexibleFCN, train_model, accuracy, count_parameters, and plot_decision_boundary helpers defined earlier in the supplied lab.')
for i, card in enumerate(full_cards, start=1):
    h = D.add_heading(f'Task {i} code cell', level=2)
    h.paragraph_format.keep_with_next = True
    p = D.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run().add_picture(str(card), width=Inches(6.55))
D.core_properties.title='Fully Connected Neural Networks Lab Report'; D.core_properties.author='Muhammad Hamza'
path=BASE/'Muhammad_Hamza_Fully_Connected_NN_Lab.docx'; D.save(path); print(path)






