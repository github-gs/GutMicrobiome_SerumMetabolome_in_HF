###### Alpha diversity

library(dplyr)
library("phyloseq")
library("ggplot2")
library(vegan)


### meta
meta_group = read.csv("metadata.csv") 
rownames(meta_group) = meta_group$sample_id

### asv table
asv_count = read.csv('ASVs-count.tsv', sep = '\t', check.names = FALSE)
rownames(asv_count) = asv_count$'#OTU ID'

### sklearn taxonomy results
taxon_annot = read.csv('taxonomy.tsv', sep = '\t', check.names = FALSE)
rownames(taxon_annot) = taxon_annot$'Feature ID'
tbl = asv_count[,2:ncol(asv_count)]
min = min(colSums(tbl))
set.seed(1)
otu = vegan::rrarefy(t(tbl), min)


estimateR = t(estimateR(otu))[,c(1,2,4)]
colnames(estimateR) = c("richness", "chao1", "ACE")

shannon = diversity(otu, index = "shannon")
simpson = diversity(otu, index = "simpson")
invsimpson = diversity(otu, index = "invsimpson")

alpha_div = cbind(estimateR, shannon, simpson, invsimpson)
print(paste0("Calculate six alpha diversities by estimateR and diversity"))
head(alpha_div, n=3)

###### Beta diversity

library(ape)
library(ade4)
library(ggplot2)
library(RColorBrewer)
library(vegan)


tab.dist <- vegdist(otu, method='bray')
pcoa <- pcoa(tab.dist)
pcoa_eig <- (pcoa$values$Relative_eig)[1:2]
sample_site <- data.frame(pcoa$vectors)[,1:2]
sample_site$names <- rownames(sample_site)
names(sample_site)[1:2] <- c('PCoA1', 'PCoA2')
sample_site = cbind(sample_site, meta_group$group) 
colnames(sample_site)[4] = 'Group'

adonis_result_group <- adonis2(tab.dist~group, meta_group, permutations = 999)


