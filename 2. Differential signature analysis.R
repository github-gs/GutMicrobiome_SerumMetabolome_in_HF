###### Gut microbiome
library(microeco)
library(ape)
library(qiime2R)
library(magrittr)
library(ggplot2)

qiimed2meco <- function(ASV_data, sample_data, taxonomy_data, phylo_tree = NULL){
	# Read ASV data
	ASV <- as.data.frame(read_qza(ASV_data)$data)
	
	#  Read metadata
	# metadata <- read_q2metadata(sample_data) # 报错q2types is not available
	metadata = read.csv(sample_data,sep = '\t') # 分组信息
	rownames(metadata) = metadata$SampleID
	rownames(metadata) <- as.character(metadata[, 1])
	metadata$Group <- factor(metadata$Group, levels = c('HF','Control'))

	# Read taxonomy table
	taxa_table <- read_qza(taxonomy_data)
	taxa_table <- parse_taxonomy(taxa_table$data)
	# Make the taxonomic table clean, this is very important.
	taxa_table %<>% tidy_taxonomy
	# Read phylo tree
	if(!is.null(phylo_tree)){
		phylo_tree <- read_qza(phylo_tree)$data
	}
	dataset <- microtable$new(sample_table = metadata, tax_table = taxa_table, otu_table = ASV, phylo_tree = phylo_tree)
	dataset



meco_dataset <- qiimed2meco(ASV_data = "dada2-table.qza", 
        sample_data = "metadata.tsv", 
        taxonomy_data = "taxonomy.qza", 
        phylo_tree = "rooted_tree.qza")
meco_dataset$cal_abund() 
}

lefse <- trans_diff$new(dataset = meco_dataset, 
                        method = "lefse", 
                        group = "Group", 
                        taxa_level = "Genus",
                        alpha = 0.01, 
                        lefse_subgroup = NULL)



###### Serum Metabolome

library(MetaboAnalystR)
mSet<-InitDataObjects("conc", "stat", FALSE);
mSet <- Read.TextData(mSet, '../metabolome_abundance.csv', "rowu", "disc");
mSet <- SanityCheckData(mSet);
mSet <- ReplaceMin(mSet);
mSet <- PreparePrenormData(mSet);
mSet <- Normalization(mSet, "NULL", "LogNorm", "MeanCenter", "S10T0", ratio=FALSE, ratioNum=20);

mSet <- FC.Anal(mSet, fc.thresh = 1.0, cmp.type = 1, FALSE)
mSet <- Ttests.Anal(mSet, nonpar=F, threshp=1, paired=FALSE, equal.var=TRUE, "fdr", FALSE)
mSet <- Volcano.Anal(mSet, FALSE, fcthresh = 1.0, cmpType = 1, nonpar = F, threshp = 1, equal.var = F, "fdr")
mSet<-OPLSR.Anal(mSet, reg=TRUE)
mSet<-OPLSDA.Permut(mSet, 100)
