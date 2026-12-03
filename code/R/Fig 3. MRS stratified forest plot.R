### EPIGENETIC SIGNATURES STRATIFIED FOREST PLOTS
here::i_am("[INPUT FILE LOCATION]/SAS programs/MRS stratified forest plot.R")


library(tidyverse)
library(ggplot2)
library(tibble)
library(knitr)
library(dplyr)
library(here)
library(patchwork)
library(forestploter)
library(grid)


#load results for plots
strat<-read_csv(here("/Tables Figures/MRS stratified.csv"))
spec(strat)

#reorder MRS
# "Metolachlor (F01)",	"Metolachlor (P1E5)",	"Lindane (P1E5)",	"Picloram (GW)",	"2,4-D (P1E5)",	"Heptachlor (F005)",	"Mesotrione (F005)",	"Mesotrione (F01)",	"Atrazine (P1E5)",	"Pollutants"	"Coarse PM 2.5-10 (P1E5)",	"Fine PM 2.5 (P1E5)",	"NO2 (GW)",	"MDS (GW)",	"AHEI (GW)",	"AHEI (P1E5)",	"Smoking (GW)",	"Smoking-Maas (GW)",	"BMI (GW)",	"Obesity (F005)"

strat$MRS <- factor(strat$MRS, levels= c("Metolachlor (F01)",	"Metolachlor (P1E5)",	"Lindane (P1E5)",	
                                         "Picloram (GW)",	"2,4-D (P1E5)",	"Heptachlor (F005)",	
                                         "Mesotrione (F005)",	"Mesotrione (F01)",	"Atrazine (P1E5)",	
                                         "Coarse PM 2.5-10 (P1E5)",	"Fine PM 2.5 (P1E5)",	"NO2 (GW)",	
                                         "MDS (GW)",	"AHEI (GW)",	"AHEI (P1E5)",	"Smoking (GW)",	
                                         "Smoking-Maas (GW)",	"BMI (GW)",	"Obesity (F005)"))



#### Race ####
Race <- ggplot(strat, aes(x = Race_ES, y = interaction(Race, MRS), xmin = Race_LCI, xmax = Race_UCI, colour = Race)) +
  geom_point(size = 3, shape = 18) +
  geom_errorbarh(width = 0.2) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "black") +
  scale_color_manual(values = c("Black"="#B158D0",
                                "White"="sandybrown"))+
  scale_y_discrete(limits = rev
                   , labels = c("", "Obesity (F005)", "", "BMI (GW)", "", "Smoking-Maas (GW)",
                                "", "Smoking (GW)", "", "AHEI (P1E5)", "", "AHEI (GW)", "", "MDS (GW)",
                                "", "NO2 (GW)", "", "Fine PM 2.5 (P1E5)", "", "Coarse PM 2.5-10 (P1E5)",
                                "", "Atrazine (P1E5)", "", "Mesotrione (F01)", "", "Mesotrione (F005)",
                                "", "Heptachlor (F005)", "", "2,4-D (P1E5)", "", "Picloram (GW)",
                                "", "Lindane (P1E5)", "", "Metolachlor (P1E5)", "", "Metolachlor (F01)")
  )+
  scale_x_continuous(breaks = seq(from=-15, to=10, by=5))+
  xlab("B (95% CI)\n Age of onset in years") +
  ylab("")+ 
  labs(color="A.) Race")+
  theme_minimal()+
  theme(legend.position = "top")+
  theme(panel.grid.major.y = element_blank(),
        panel.grid.minor.y = element_blank())



#### ADI ####
ADI <- ggplot(strat, aes(x = ADI_ES, y = interaction(ADI, MRS), xmin = ADI_LCI, xmax = ADI_UCI, colour = ADI)) +
  geom_point(size = 3, shape = 18) +
  geom_errorbarh(width = 0.2) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "black") +
  scale_color_manual(values = c("High"="#B158D0",
                                "Low"="sandybrown"))+
  scale_y_discrete(limits = rev,
                    labels = c("", "Obesity (F005)", "", "BMI (GW)", "", "Smoking-Maas (GW)",
                              "", "Smoking (GW)", "", "AHEI (P1E5)", "", "AHEI (GW)", "", "MDS (GW)",
                              "", "NO2 (GW)", "", "Fine PM 2.5 (P1E5)", "", "Coarse PM 2.5-10 (P1E5)",
                              "", "Atrazine (P1E5)", "", "Mesotrione (F01)", "", "Mesotrione (F005)",
                              "", "Heptachlor (F005)", "", "2,4-D (P1E5)", "", "Picloram (GW)",
                              "", "Lindane (P1E5)", "", "Metolachlor (P1E5)", "", "Metolachlor (F01)"))+
  scale_x_continuous(breaks = seq(from=-15, to=10, by=5))+
  xlab("B (95% CI)\n Age of onset in years") +
  ylab("")+ 
  labs(color="B.) ADI")+
  theme_minimal()+
  theme(legend.position = "top")+
  theme(panel.grid.major.y = element_blank(),
        panel.grid.minor.y = element_blank())
  


#### state ####
state <- ggplot(strat, aes(x = ST_ES, y = interaction(strat$State, MRS), xmin = ST_LCI, xmax = ST_UCI, colour = State)) +
  geom_point(size = 3, shape = 18) +
  geom_errorbarh(width = 0.2) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "black") +
  scale_color_manual(values = c("Detroit, MI"="#B158D0",
                                "Louisiana"="sandybrown"))+
  scale_y_discrete(limits = rev,
                   labels = c("", "Obesity (F005)", "", "BMI (GW)", "", "Smoking-Maas (GW)",
                              "", "Smoking (GW)", "", "AHEI (P1E5)", "", "AHEI (GW)", "", "MDS (GW)",
                              "", "NO2 (GW)", "", "Fine PM 2.5 (P1E5)", "", "Coarse PM 2.5-10 (P1E5)",
                              "", "Atrazine (P1E5)", "", "Mesotrione (F01)", "", "Mesotrione (F005)",
                              "", "Heptachlor (F005)", "", "2,4-D (P1E5)", "", "Picloram (GW)",
                              "", "Lindane (P1E5)", "", "Metolachlor (P1E5)", "", "Metolachlor (F01)"))+
  scale_x_continuous(breaks = seq(from=-35, to=20, by=5))+
  xlab("B (95% CI)\n Age of onset in years") +
  ylab("")+ 
  labs(color="C.) State")+
  theme_minimal()+
  theme(legend.position = "top")+
  theme(panel.grid.major.y = element_blank(),
        panel.grid.minor.y = element_blank())


#### MEEI ####
MEEI <- ggplot(strat, aes(x = MEEI_ES, y = interaction(MEEI, MRS), xmin = MEEI_LCI, xmax = MEEI_UCI, colour = MEEI)) +
  geom_point(size = 3, shape = 18) +
  geom_errorbarh(width = 0.2) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "black") +
  scale_color_manual(values = c("High"="#B158D0",
                                "Low"="sandybrown"))+
  scale_y_discrete(limits = rev,
                   labels = c("", "Obesity (F005)", "", "BMI (GW)", "", "Smoking-Maas (GW)",
                              "", "Smoking (GW)", "", "AHEI (P1E5)", "", "AHEI (GW)", "", "MDS (GW)",
                              "", "NO2 (GW)", "", "Fine PM 2.5 (P1E5)", "", "Coarse PM 2.5-10 (P1E5)",
                              "", "Atrazine (P1E5)", "", "Mesotrione (F01)", "", "Mesotrione (F005)",
                              "", "Heptachlor (F005)", "", "2,4-D (P1E5)", "", "Picloram (GW)",
                              "", "Lindane (P1E5)", "", "Metolachlor (P1E5)", "", "Metolachlor (F01)"))+
  scale_x_continuous(breaks = seq(from=-15, to=15, by=5))+
  xlab("B (95% CI)\n Age of onset in years") +
  ylab("")+ 
  labs(color="D.) MEEI")+
  theme_minimal()+
  theme(legend.position = "top")+
  theme(panel.grid.major.y = element_blank(),
        panel.grid.minor.y = element_blank())



####  plots ####

MRSstrat <- (Race | ADI)/(state|MEEI)








