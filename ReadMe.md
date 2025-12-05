<img width="432" height="90" alt="image" src="https://github.com/user-attachments/assets/1ede9a83-8f6d-4fad-9d5f-0ad869d36b9c" />![](https://img.shields.io/badge/Python-3.12-brightgreen) ![](https://img.shields.io/badge/R-4.4.1-lightgrey) ![](https://img.shields.io/badge/Version-dev-yellowgreen) [![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/github-gs//HEAD) ![](https://img.shields.io/badge/lisense-MIT-orange) 

# GutMicrobiome_SerumMetabolome_in_HF
## *Phocaeicola vulgatus–mediated metabolism of 5’-methylthioadenosine alleviates myocardial mitochondrial dysfunction in heart failure*  

Our study comprehensively evaluated the diagnostic potential of gut microbes and serum metabolites in HF and delineates causal microbiome–metabolite interactions contributing to HF pathogenesis, thereby highlighting potential therapeutic targets for HF.  
  
  

    
### Descriptions for scripts

### 1. Diversity analysis  

Calculating alpha and beta diversity of microbiome in HF patients and controls. 

### 2.Differential analysis 

Identifying differential signatures of gut microbiome and serum metabolome in HF patients compared to controls.

### 3.Model contruction with FNN  

Feedforward neural network (FNN) was employed to construct the diagnostic model:  
	
	(1) Neuron network construction  

	(2) Ten fold cross-validation  

	(3) Model trainning   

	(4) Model testing  

### 4. Causal inference 

The causal inference was conducted by the Peter–Clark (PC) algorithm, followed by quantitative estimation of causal effect sizes with the DoWhy framework, and significance testing was calculated via 999-permutation analysis.

### 5. Mediation analysis

Mediation analysis was performed to assess whether specific metabolites mediate the effects of gut microbes on HF (and vice versa), adjusting for age, gender, and BMI; significant microbe–metabolite–HF linkages were identified based on combined correlation, causal inference, and mediation significance after FDR correction.


