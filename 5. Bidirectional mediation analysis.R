library(mediation)
library(lme4)


# meta
meta_group = read.csv("meta_info.csv") # 分组信息

# abundance
genus = read.csv('Genus_abund.csv')
metabolite = read.csv('metabolome_abundance.tsv',sep = '\t')


Summary_df = data.frame(matrix(ncol = 26, nrow = 1))
colnames(Summary_df) = c('Microbe','Metabolite','Pval_mediate','coef_mediate','coefCI_mediate','Pval_direct',
        'coef_direct','coefCI_direct','Pval_total','coef_total','coefCI_total',
        'Pval_ratio','coef_ratio','coefCI_ratio',
        # 'beta_XM','pval_XM','beta_XY','pval_XY','beta_MY','pval_MY',
        'inverse_Pval_mediate','inverse_coef_mediate','inverse_coefCI_mediate','inverse_Pval_direct',
        'inverse_coef_direct','inverse_coefCI_direct','inverse_Pval_total','inverse_coef_total','inverse_coefCI_total',
        'inverse_Pval_ratio','inverse_coef_ratio','inverse_coefCI_ratio')


for(i in 1:nrow(genus)){ 
    micro_name = rownames(genus)[i]

    for(j in 1:nrow(metabolite)){  
        metabo_name = rownames(metabolite)[j]
        # 计算mediation effect among microbe, metabolite, pheno
        data=data.frame(cbind(t(genus[i,]), t(metabolite[j,]), meta_group[,5], meta_group[,c(6,7,10)] )) 
        colnames(data)=c("X","M","Y",'age','gender','BMI') 
        data=na.omit(data)


        tryCatch({
            model.m=lm(M ~ X + age + gender + BMI , data) #
            model.y=glm(Y ~ X + M + age + gender + BMI , data, family = binomial)

            summary=summary(mediate(model.m ,model.y,treat = "X", mediator = "M",boot = F,sims = 100))
            output = c(micro_name,metabo_name,summary$d.avg.p, summary$d.avg, paste(names(summary$d.avg.ci[1]),':',summary$d.avg.ci[1],';',names(summary$d.avg.ci[2]),':',summary$d.avg.ci[2],sep=''),
            summary$z.avg.p, summary$z.avg, paste(names(summary$z.avg.ci[1]),':',summary$z.avg.ci[1],';',names(summary$z.avg.ci[2]),':',summary$z.avg.ci[2],sep=''), 
            summary$tau.p, summary$tau.coef,paste(names(summary$tau.ci[1]),':',summary$tau.ci[1],';',names(summary$tau.ci[2]),':',summary$tau.ci[2],sep=''),
            summary$n.avg.p, summary$n.avg, paste(names(summary$n.avg.ci[1]),':',summary$n.avg.ci[1],';',names(summary$n.avg.ci[2]),':',summary$n.avg.ci[2],sep='')
            # beta_a, pval_a, beta_b, pval_b, beta_c_prime, pval_c_prime
            )

            #inverse mediate
            colnames(data)=c("X","Y","M",'age','gender','BMI')
            model.m=glm(M ~ X + age + gender + BMI , data, family = binomial) #
            model.y=glm(Y ~ X + M + age + gender + BMI , data, family = binomial)#
            summary=summary(mediate(model.m ,model.y,treat = "X", mediator = "M",boot = F,sims = 100))
            output_inverse = c(summary$d.avg.p, summary$d.avg, paste(names(summary$d.avg.ci[1]),':',summary$d.avg.ci[1],';',names(summary$d.avg.ci[2]),':',summary$d.avg.ci[2],sep=''),
            summary$z.avg.p, summary$z.avg, paste(names(summary$z.avg.ci[1]),':',summary$z.avg.ci[1],';',names(summary$z.avg.ci[2]),':',summary$z.avg.ci[2],sep=''), 
            summary$tau.p, summary$tau.coef,paste(names(summary$tau.ci[1]),':',summary$tau.ci[1],';',names(summary$tau.ci[2]),':',summary$tau.ci[2],sep=''),
            summary$n.avg.p, summary$n.avg, paste(names(summary$n.avg.ci[1]),':',summary$n.avg.ci[1],';',names(summary$n.avg.ci[2]),':',summary$n.avg.ci[2],sep=''))

            output_combined = c(output, output_inverse)

            Summary_df = rbind(Summary_df,output_combined)
            }, error = function(e) {

            cat(sprintf("Error in microbe %s and metabolite %s: %s\n", micro_name, metabo_name, e$message))
        })
            


        print(j)
    }
}


