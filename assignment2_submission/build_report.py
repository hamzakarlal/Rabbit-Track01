import os, time, json, textwrap, random
os.environ['MPLCONFIGDIR'] = os.path.join(os.path.dirname(__file__), '.mplconfig')
import numpy as np
import torch
import torch.nn as nn
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from pathlib import Path

OUT=Path(__file__).parent
SEED=42
torch.set_num_threads(1)
torch.manual_seed(SEED); np.random.seed(SEED)
def make_spirals(n_per_class=400, noise=0.03, seed=0):
    rng=np.random.default_rng(seed); theta=np.sqrt(rng.random(n_per_class))*3*np.pi; r=theta/(3*np.pi)
    arm=np.stack([r*np.cos(theta),r*np.sin(theta)],axis=1); arm+=noise*rng.standard_normal(arm.shape)
    X=np.concatenate([arm,-arm],axis=0); y=np.concatenate([np.zeros(n_per_class),np.ones(n_per_class)])
    return X.astype(np.float32),y.astype(np.int64)
X,y=make_spirals(); rng=np.random.default_rng(SEED); perm=rng.permutation(len(X)); X,y=X[perm],y[perm]; split=int(.8*len(X))
X_train,y_train=torch.from_numpy(X[:split]),torch.from_numpy(y[:split]); X_test,y_test=torch.from_numpy(X[split:]),torch.from_numpy(y[split:])
class FlexibleFCN(nn.Module):
    def __init__(self, hidden_sizes, input_size=2, output_size=2):
        super().__init__(); layers=[]; in_features=input_size
        for width in hidden_sizes:
            layers.extend([nn.Linear(in_features,width),nn.ReLU()]); in_features=width
        layers.append(nn.Linear(in_features,output_size)); self.net=nn.Sequential(*layers)
    def forward(self,x): return self.net(x)
class LinearOnlyFCN(nn.Module):
    def __init__(self, hidden_sizes, input_size=2, output_size=2):
        super().__init__(); layers=[]; n=input_size
        for width in hidden_sizes: layers.append(nn.Linear(n,width)); n=width
        layers.append(nn.Linear(n,output_size)); self.net=nn.Sequential(*layers)
    def forward(self,x): return self.net(x)
def count_parameters(m): return sum(p.numel() for p in m.parameters())
def accuracy(m,X,y):
    m.eval()
    with torch.no_grad(): return (m(X).argmax(1)==y).float().mean().item()
def train_model(m,Xtr,ytr,Xte,yte,epochs=1000,lr=.01):
    criterion=nn.CrossEntropyLoss(); opt=torch.optim.Adam(m.parameters(),lr=lr); hist=[]; start=time.perf_counter()
    for _ in range(epochs):
        m.train(); loss=criterion(m(Xtr),ytr); opt.zero_grad(); loss.backward(); opt.step(); hist.append(loss.item())
    return {'params':count_parameters(m),'train_acc':accuracy(m,Xtr,ytr),'test_acc':accuracy(m,Xte,yte),'time':time.perf_counter()-start,'loss_history':hist}
def fit(hs,epochs=1000,lr=.01,linear=False,Xtr=X_train,ytr=y_train,Xte=X_test,yte=y_test):
    torch.manual_seed(SEED); m=(LinearOnlyFCN if linear else FlexibleFCN)(hs); return m,train_model(m,Xtr,ytr,Xte,yte,epochs,lr)
def boundary(ax,m,Xv,yv,title):
    xmin,xmax=Xv[:,0].min()-.2,Xv[:,0].max()+.2; ymin,ymax=Xv[:,1].min()-.2,Xv[:,1].max()+.2
    xx,yy=np.meshgrid(np.linspace(xmin,xmax,180),np.linspace(ymin,ymax,180)); grid=torch.from_numpy(np.c_[xx.ravel(),yy.ravel()].astype('float32'))
    with torch.no_grad(): zz=m(grid).argmax(1).numpy().reshape(xx.shape)
    ax.contourf(xx,yy,zz,alpha=.3,cmap='coolwarm'); ax.scatter(Xv[:,0],Xv[:,1],c=yv,cmap='coolwarm',s=9,edgecolors='k',linewidths=.2); ax.set_title(title,fontsize=9); ax.set_xticks([]); ax.set_yticks([]); ax.set_aspect('equal')
# Dataset image
fig,ax=plt.subplots(figsize=(4.8,4.2)); ax.scatter(X_train[:,0],X_train[:,1],c=y_train,cmap='coolwarm',s=12,edgecolors='k',linewidths=.2); ax.set_title('Two interleaved spiral classes'); ax.set_xlabel('Feature 1'); ax.set_ylabel('Feature 2'); ax.axis('equal'); fig.tight_layout(); fig.savefig(OUT/'dataset.png',dpi=180); plt.close(fig)
# Task 1 parameter counts
archs1=[[4],[16],[64],[8,8],[8,8,8,8],[32,32]]
params1={str(h):count_parameters(FlexibleFCN(h)) for h in archs1}
# Task2
width_results={};
for w in [1,2,4,8,16,64]: width_results[w]=fit([w])
fig,axes=plt.subplots(2,3,figsize=(10,6.8))
for ax,(w,(m,r)) in zip(axes.ravel(),width_results.items()): boundary(ax,m,X_test.numpy(),y_test.numpy(),f'Width {w} | test {r["test_acc"]:.3f}')
fig.suptitle('Task 2 | one hidden layer'); fig.tight_layout(); fig.savefig(OUT/'width_boundaries.png',dpi=180); plt.close(fig)
# Task3
depth_results={}

for d in [0,1,2,3,4]: depth_results[d]=fit([8]*d)
fig,axes=plt.subplots(1,5,figsize=(14,3.3))
for ax,(d,(m,r)) in zip(axes,depth_results.items()): boundary(ax,m,X_test.numpy(),y_test.numpy(),f'Depth {d} | {r["test_acc"]:.3f}')
fig.suptitle('Task 3 | width 8 per hidden layer'); fig.tight_layout(); fig.savefig(OUT/'depth_boundaries.png',dpi=180); plt.close(fig)
fig,ax=plt.subplots(figsize=(7,4))
for d,(m,r) in depth_results.items(): ax.plot(r['loss_history'],label=f'{d} hidden layers')
ax.set(xlabel='Epoch',ylabel='Training loss',title='Task 3 | training loss by depth'); ax.grid(alpha=.25); ax.legend(); fig.tight_layout(); fig.savefig(OUT/'depth_loss.png',dpi=180); plt.close(fig)
# Task4
m_lin,r_lin=fit([16,16,16],linear=True); m_relu,r_relu=fit([16,16,16])
fig,axes=plt.subplots(1,2,figsize=(8,3.7)); boundary(axes[0],m_lin,X_test.numpy(),y_test.numpy(),f'Without ReLU | {r_lin["test_acc"]:.3f}'); boundary(axes[1],m_relu,X_test.numpy(),y_test.numpy(),f'With ReLU | {r_relu["test_acc"]:.3f}'); fig.suptitle('Task 4 | same layer sizes, different activation'); fig.tight_layout(); fig.savefig(OUT/'activation_compare.png',dpi=180); plt.close(fig)
# Task5 candidate comparison
candidates=[[4],[8],[16],[4,4],[8,8],[16,16],[32,32],[8,8,8],[16,16,16],[32,32,32]]
candidate_res=[]
for arch in candidates:
    m,r=fit(arch); candidate_res.append({'arch':arch,'params':r['params'],'train_acc':r['train_acc'],'test_acc':r['test_acc'],'time':r['time']})
qual=[x for x in candidate_res if x['test_acc']>=.95]
# Try requested longer training only if baseline set has no qualifying network.
if not qual:
    for arch in candidates:
        m,r=fit(arch,epochs=2000,lr=.005); item={'arch':arch,'params':r['params'],'train_acc':r['train_acc'],'test_acc':r['test_acc'],'time':r['time']}; candidate_res.append(item)
    qual=[x for x in candidate_res if x['test_acc']>=.95]
smallest=min(qual,key=lambda x:x['params']) if qual else None
fig,axes=plt.subplots(1,2,figsize=(10,4.2))
for row in candidate_res:
    label=str(row['arch']); axes[0].scatter(row['params'],row['test_acc'],s=35); axes[0].annotate(label,(row['params'],row['test_acc']),fontsize=7,xytext=(3,3),textcoords='offset points'); axes[1].scatter(row['time'],row['test_acc'],s=35); axes[1].annotate(label,(row['time'],row['test_acc']),fontsize=7,xytext=(3,3),textcoords='offset points')
axes[0].set(xlabel='Learnable parameters',ylabel='Test accuracy',title='Accuracy vs parameter count'); axes[1].set(xlabel='Training time (seconds)',ylabel='Test accuracy',title='Accuracy vs training time');
for ax in axes: ax.axhline(.95,color='#dc625a',ls='--',lw=1); ax.grid(alpha=.2); ax.set_ylim(.45,1.02)
fig.tight_layout(); fig.savefig(OUT/'candidate_tradeoffs.png',dpi=180); plt.close(fig)
# Task6 small dataset overfit check
X_small,y_small=X_train[:40],y_train[:40]
small_model,small_res=fit([4],Xtr=X_small,ytr=y_small)
large_model,large_res=fit([128,128,128],epochs=1500,Xtr=X_small,ytr=y_small)
# refresh train accuracy with actual small train subset already recorded; test full set
fig,axes=plt.subplots(1,2,figsize=(8,3.8)); boundary(axes[0],small_model,X_small.numpy(),y_small.numpy(),f'[4] | test {small_res["test_acc"]:.3f}'); boundary(axes[1],large_model,X_small.numpy(),y_small.numpy(),f'[128,128,128] | test {large_res["test_acc"]:.3f}'); fig.suptitle('Task 6 | boundaries after training on 40 samples'); fig.tight_layout(); fig.savefig(OUT/'overfit_boundaries.png',dpi=180); plt.close(fig)
results={'params_task1':params1,'width':{str(k):{'params':v[1]['params'],'train':v[1]['train_acc'],'test':v[1]['test_acc'],'time':v[1]['time']} for k,v in width_results.items()},'depth':{str(k):{'params':v[1]['params'],'train':v[1]['train_acc'],'test':v[1]['test_acc'],'time':v[1]['time'],'loss_start':v[1]['loss_history'][0],'loss_end':v[1]['loss_history'][-1]} for k,v in depth_results.items()},'activation':{'linear':{'train':r_lin['train_acc'],'test':r_lin['test_acc'],'params':r_lin['params']},'relu':{'train':r_relu['train_acc'],'test':r_relu['test_acc'],'params':r_relu['params']}},'candidates':candidate_res,'smallest_good':smallest,'overfit':{'small':{'params':small_res['params'],'train':small_res['train_acc'],'test':small_res['test_acc'],'gap':small_res['train_acc']-small_res['test_acc']},'large':{'params':large_res['params'],'train':large_res['train_acc'],'test':large_res['test_acc'],'gap':large_res['train_acc']-large_res['test_acc']}},'split':{'train':len(y_train),'test':len(y_test)}}
(OUT/'results.json').write_text(json.dumps(results,indent=2))
print(json.dumps(results,indent=2))
