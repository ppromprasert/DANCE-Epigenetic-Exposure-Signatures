########## EPIGENETIC SIGNATURES X AGE

here::i_am("[INPUT FILE LOCATION]/MRS x age plot.R")

library(tidyverse)
library("RColorBrewer")
library(tidyr)
library(dplyr)
library(ggplot2)
library(patchwork)
library(readxl)  
library(reshape2)
library(here)

mrs <- read_csv(here("epigenetic sigs.csv"))


#create EO vs LO CRC var
mrs <- mrs %>% mutate(Onset = case_when(
  agecat == "<50" ~ "Early",
  agecat == "65+" ~ "Late"
))

names(mrs)

mrs <-na.omit(mrs)

mrs$Onset <- factor(mrs$Onset, levels = c("Early", "Late"))

#scatter plot of MRS by age group -- INSERT MRS AND CHANGE TITLE
#sigs: CombGW__NO2, CombGW__PICLORAM, CombP1E5__A_2_4_D, CombF01__METOLACHLOR,
# CombP1E5__LINDANE, CombF005__HEPTACHLOR, CombP1E5__pm2_510, CombGW__smoking_sm13
# CombF005__Obesity, CombGW__MDS

#sigs: "NO2 (GW)\np=0.13", "Picloram (GW)\np=0.41", "2,4-D (P1E5)\np=0.04", "Metolachlor (F01)\np=0.02",
# "Lindane (P1E5)\np<0.01", "Heptachlor (F005)\np=0.02", "PM 2.5-10 (P1E5)\np=0.03", "Smoking-Maas (GW)\np=0.05"
# "Obesity (F005)\np=0.01", "MDS (GW)\np=0.02"


MDS <-  ggplot(mrs, aes(x=CombGW__MDS , y=Onset, color = Onset))+
  geom_point(size = 2.5, alpha = 0.35) +
    stat_summary(
    fun = "mean", 
    geom = "point", 
    shape = 18, 
    size = 6, 
    aes(color = Onset)
  ) +
  scale_y_discrete(limits = rev(levels(mrs$Onset)))+
 scale_x_continuous(limits = c(-3, 3))+
 labs(y="MDS (GW)\np=0.02")+ 
  # labs(x="Standarized methylation risk score (MRS)")+ #only for bottom plot (obesity)
  scale_color_manual(values = c("Late" = "#00688B", "Early" = "#CD2626")) +
  theme_minimal()+
  #theme(legend.position = "top")+ #only for top plot (metolachlor)
  theme(legend.position = "none")+ #all plots except top plot (metolachlor)
  theme(panel.grid.major.y = element_blank(), panel.grid.minor.y = element_blank())+
  theme(
    axis.title.y = element_text(angle = 0, vjust = 0.5),
       axis.text.x  = element_blank(), #all plots except bottom plot (obesity)
       axis.title.x = element_blank(), #all plots except bottom plot (obesity)
    # axis.line.x = element_line(colour = "black", linewidth = 0.5), #only for bottom plot (obesity)
    axis.text.y  = element_blank(), 
    axis.ticks.y = element_blank()
  )


#stack plots
sigplot <- metolachlor / lindane / picloram / A24D / heptachlor / pm2510 / NO2 / smokingmaas / MDS / obesity
sigplot

