import pandas as pd
import numpy as np
from matplotlib import pyplot as plt
from matplotlib import cm
from matplotlib import axes
import networkx as nx

# casual discovery package
from cdt.causality.graph import PC
from cdt.data import load_dataset


def generate_network_G(edges,nodes):

    G_edges = [(list(edges['Source'])[i],list(edges['Target'])[i],{'Weight':list(edges['Weight'])[i],'Pos/Neg':list(edges['Pos/Neg'])[i],'Correlation':list(edges['Correlation'])[i],'P-value':list(edges['P-value'])[i],'FDR':list(edges['FDR'])[i]}) for i in range(edges.shape[0])]

    #生成图
    G = nx.Graph()                    #无向图
    G.add_edges_from(G_edges)
    labels={}
    for node in G.nodes():
        labels[node]=str(node)

    node_dic = {}
    for i in range(len(nodes.index)):
        name = list(nodes['Id'])[i]
        ty = list(nodes['Type'])[i]
        label = list(nodes['Label'])[i]
        node_dic[name] = {'name':name,'type':ty,'label':label}
        
    for i in G._node.keys():
        if i in node_dic.keys():
            G._node[i] = node_dic[i]
    
    return G


def causal_discovery(data, G, group, save_path):
    
    from cdt.causality.graph import GES, LiNGAM, PC, CAM
    
    obj = PC()
    output = obj.predict(data.T, G) 
    
    return output



import random

class Causal_Inference_Modeling:
    def __init__(self,causal_inference_df,dot,Source,Target):
        self.causal_inference_df = causal_inference_df
        self.dot = dot
        self.index = Source
        self.outcome = self.causal_inference_df[Target]

        self.Target = Target
        self.Source = Source


    def Causal_Inference_class(self):   ######## causal inference process
        model = CausalModel(
            data = self.causal_inference_df,
            treatment = self.Source,
            outcome = self.Target,
            graph = self.dot
            )

        identified_estimand = model.identify_effect() #proceed_when_unidentifiable=True ; method_name="id-algorithm"

        causal_estimate = model.estimate_effect(identified_estimand,method_name="backdoor.linear_regression") ##  LogisitcRegression

        value = causal_estimate.value


        expr = causal_estimate.realized_estimand_expr  

        ######## Permutation
        random_cev = self.permutation_func(expr)
        

        random_cev.append(value)
        random_cev = pd.Series(random_cev)

        return random_cev


    def permutation_func(self,expr):  

        random_cev = []

        for i in range(999):
            outcome = np.random.permutation(self.outcome) 
   

            temp_feature = [item.split('*') for item in expr.split('~')[1].split('+')]
            temp = []
            for item in temp_feature:
                temp += item
            temp = list(set(temp))

            features = self.causal_inference_df[temp]

            from sklearn import linear_model
            model = linear_model.LinearRegression()
            model.fit(features, outcome) 
            coefficients = model.coef_ 

            value = coefficients[0] 
            random_cev.append(value)
        return random_cev

class Significance_Evaluation:
    def __init__(self,CEV_df,effect_relation):
        self.CEV_df = CEV_df
        self.Effect_Relation = effect_relation

    def compute_significance(self,CEV_series): 
        CEV_list = list(CEV_series)
        bias = [item for item in CEV_list if item >= CEV_list[-1]]
        sig = len(bias)/1000
        return sig

    def applyfunc(self):
        sig_df = self.CEV_df.apply(self.compute_significance,axis = 'rows')
        combined_df = pd.DataFrame({'Effect_Relation':self.Effect_Relation, 'Causal_Estimated_Value':list(self.CEV_df.iloc[-1,:]), 'Pvalue':list(sig_df)} )

        return combined_df

