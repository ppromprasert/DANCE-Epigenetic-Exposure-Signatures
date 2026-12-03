########## EPIGENETIC SIGNATURES X DANCE EXPOSURES HEATMAPS

here::i_am("[INPUT FILE LOCATION]/SAS programs/MRS x exposures heatmap.R")

library(tidyverse)
library("RColorBrewer")
#library(wesanderson)
library(tidyr)
library(dplyr)
library(ggplot2)
require("ggplot2")
library(patchwork)
library(readxl)  
library(reshape2)
library(here)
library(Hmisc)



#### Correlation heatmap  ####

# %let envsigs = CombP1E5__Lindane CombF01__Metolachlor CombP1E5__Metolachlor CombP1E5__A_2_4_D CombGW__Picloram 
# CombF005__HEPTACHLOR CombF005__MESOTRIONE CombF01__MESOTRIONE CombP1E5__ATRAZINE CombP1E5__pm2_510 CombP1E5__pm2_5 CombGW__NO2;
# %let lifesigs= CombGW__MDS CombGW__AHEI CombP1E5__AHEI CombGW__smoking CombGW__smoking_sm13 ; 
# %let metsigs = CombGW__BMI CombF005__obesity; 
# %let envex = meii_value heavyprec heatw coldw tri pm25 ozone uv noise greenaopens radcont ADI2015__TRANK_fi_l;
# %let BMI = BMI_current bmi_PREDX;
# %let lifestyle = acs_diet dietscore diet_fruit diet_veg diet_fastfood diet_procmeat diet_redmeat diet_soda smoke_sts Smoke_ecigever;

#Spearman correlation 

mrs <- read_csv(here("epigenetic sigs exposures.csv"))
names(mrs)

#dropping ACS diet variable, pm2.5 and ozone (repeated)
mrs <- subset(mrs, select= -c(acs_diet, pm25_up, ozone_up, total_low_kg))

#reordering
mrs <- mrs %>% select(MEII_value,  ADI2015__TRANK_fi_l, heavyprec,   heatw,  
               coldw,   tri, pm25,   
               ozone,  uv,  noise,  greenaopens,
               radcont, Agricultural_pesticides, total_high_kg,
               BMI_CURRENT, bmi_PREDX, dietscore, 
               Diet_fruit,  Diet_veg,   
               Diet_procmeat,   Diet_redmeat,  Diet_fastfood, Diet_soda,   smoke_sts, Smoke_ecigever,  
               CombGW__PICLORAM, CombP1E5__A_2_4_D,  CombP1E5__ATRAZINE, 
               CombP1E5__LINDANE, CombF005__MESOTRIONE, CombF01__MESOTRIONE, 
               CombP1E5__METOLACHLOR, CombF01__METOLACHLOR, CombF005__HEPTACHLOR,  
               CombP1E5__pm2_5, CombP1E5__pm2_510, CombGW__NO2,  
               CombGW__smoking, CombGW__smoking_sm13,  CombF005__Obesity, CombGW__BMI, CombGW__AHEI,  CombP1E5__AHEI, CombGW__MDS
               )

colnames(mrs) <- c( "MEEI", "ADI", "heavy precipitation", "heatwave", "coldwave", "TRI", 
                    "PM 2.5", "ozone" ,"UV", "noise", "greenspace", "radon", "pesticides, rank", "pesticides, kg",
                    "BMI current",  "BMI pre-dx", "diet score", "fruit","vegetables",             
                     "processed meat", "red meat", "fast food", "soda", "smoking", "e-cig smoking",
                    "MRS:picloram (GW)", "MRS:2,4-D (P1E5)", "MRS:atrazine (P1E5)", "MRS:lindane (P1E5)", "MRS:mesotrione (F005)",
                    "MRS:mesotrione (F01)", "MRS:metolachlor (P1E5)", "MRS:metolachlor (F01)",   
                    "MRS:heptachlor (F005)", "MRS:PM 2.5 (P1E5)", "MRS:PM 2.5-10 (P1E5)",      
                    "MRS:NO2 (GW)", "MRS:smoking (GW)", "MRS:smoking-Maas (GW)",   
                    "MRS:obesity (F005)", "MRS:BMI (GW)", "MRS:AHEI (GW)", "MRS:AHEI (P1E5)",         
                    "MRS:MDS (GW)" 
                    )




####Environmental#### 
env <- c("MEEI", "ADI", "heavy precipitation", "heatwave", "coldwave", "TRI", 
         "PM 2.5", "ozone" ,"UV", "noise", "greenspace", "radon", "pesticides, rank", "pesticides, kg",
         "MRS:picloram (GW)", "MRS:2,4-D (P1E5)", "MRS:atrazine (P1E5)", "MRS:lindane (P1E5)", "MRS:mesotrione (F005)",
         "MRS:mesotrione (F01)", "MRS:metolachlor (P1E5)", "MRS:metolachlor (F01)",   
         "MRS:heptachlor (F005)", "MRS:PM 2.5 (P1E5)", "MRS:PM 2.5-10 (P1E5)",      
         "MRS:NO2 (GW)")

envcor <- round(cor(mrs[, env], method="spearman", use = "pairwise.complete.obs"),2)

#pulling pvalues
envmatrix <- as.matrix(mrs[, env])

envcor_P <- rcorr(envmatrix, type="spearman")
envcor_P <-envcor_P$P


#keeping only lower triangle of corr coefs
get_lower_tri<-function(envcor){
  envcor[upper.tri(envcor)] <- NA
  return(envcor)
}
envcor <- get_lower_tri(envcor)
envcor_P <-get_lower_tri(envcor_P)

#converting corr matrix to long form
cor <- melt(envcor, na.rm = TRUE)
p_long <- melt(envcor_P, na.rm = T)
  p_long <- rename(p_long, p_val=value)

#merging corr coefs with P-values
env_cor_P <- left_join(cor, p_long, by = c("Var1", "Var2")) %>%
  mutate(p_val = ifelse(Var1 == Var2, 0, p_val)) # Set diagonal p-value to 0 to avoid NAs

#creating bolding for p-val <.05
env_cor_P <- env_cor_P %>% mutate(
  font_style = ifelse(p_val < 0.05, "bold", "plain")
)

#heatmap
envHM <- ggplot(data=env_cor_P, aes(x=Var1, y=Var2, fill=value)) +
  geom_tile(color = "white")+
  scale_fill_gradient2(low = "royalblue3", high = "red2", mid = "white", na.value = "white",
                       midpoint = 0, limit = c(-1,1), space = "Lab", 
                       name="Spearman\ncorrelation") +
  theme_minimal()+ 
  theme(axis.text.x = element_text(angle = 45, vjust = 1, 
                                   size = 20, hjust = 1),
        axis.text.y=element_text(size = 20),
        panel.grid.major = element_blank())+
  labs(x=NULL, y =NULL, title = "A) Environmental")+
  theme(plot.title = element_text(size=25))+
  theme(legend.text = element_text(size = 14),
        legend.title = element_text(size = 16))+
  geom_text(aes(Var1, Var2, label=sprintf("%.2f",value), fontface = font_style), color="black", size=6)

envHM




####Lifestyle#### 
life <- c("BMI current",  "BMI pre-dx", "diet score", #"ACS diet", 
          "fruit","vegetables",             
          "processed meat", "red meat", "fast food", "soda", "smoking", "e-cig smoking",
          "MRS:smoking (GW)", "MRS:smoking-Maas (GW)", "MRS:obesity (F005)", "MRS:BMI (GW)", 
          "MRS:AHEI (GW)", "MRS:AHEI (P1E5)", "MRS:MDS (GW)")

lifecor <- round(cor(mrs[, life], method="spearman", use = "pairwise.complete.obs"),2)

#pulling pvalues
lifematrix <- as.matrix(mrs[, life])

lifecor_P <- rcorr(lifematrix, type="spearman")
lifecor_P <-lifecor_P$P

#keeping only lower triangle of corr coefs
get_lower_tri<-function(lifecor){
  lifecor[upper.tri(lifecor)] <- NA
  return(lifecor)
}
lifecor <- get_lower_tri(lifecor)
lifecor_P <- get_lower_tri(lifecor_P)

#converting corr matrix to long form
cor <- melt(lifecor, na.rm = TRUE)
p_long <- melt(lifecor_P, na.rm = T)
p_long <- rename(p_long, p_val=value)

#merging corr coefs with P-values
life_cor_P <- left_join(cor, p_long, by = c("Var1", "Var2")) %>%
  mutate(p_val = ifelse(Var1 == Var2, 0, p_val)) # Set diagonal p-value to 0 to avoid NAs

#creating bolding for p-val <.05
life_cor_P <- life_cor_P %>% mutate(
  font_style = ifelse(p_val < 0.05, "bold", "plain")
)


#heatmap
lifeHM <- ggplot(data=life_cor_P, aes(x=Var1, y=Var2, fill=value)) +
  geom_tile(color = "white")+
  scale_fill_gradient2(low = "royalblue3", high = "red2", mid = "white", na.value = "white",
                       midpoint = 0, limit = c(-1,1), space = "Lab", 
                       name="Spearman\ncorrelation") +
  theme_minimal()+ 
  theme(axis.text.x = element_text(angle = 45, vjust = 1, 
                                   size = 20, hjust = 1),
        axis.text.y=element_text(size =20),
        panel.grid.major = element_blank())+
  theme(plot.title = element_text(size=25))+
  theme(legend.text = element_text(size = 14),
        legend.title = element_text(size = 16))+
  labs(x=NULL, y =NULL, title = "B) Lifestyle/body composition")+
  geom_text(aes(Var1, Var2, label=sprintf("%.2f",value), fontface = font_style), color="black", size=6)



lifeHM

# combined plot
HMcomb <- envHM / lifeHM + plot_layout(heights = c(1.7, 1))




