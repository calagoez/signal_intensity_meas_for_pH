# The two imageJ macros presented here are used for mean fluorescence intensity measurements from microscopy images of cells expressing pH biosensor pHLuorin2. The macros can be adapted for other microscopy-based fluorescence intensity measurements of other ratiometric fluorophores.



## macro\_intensity\_wholecell is used for measuring fluorescence intensities in pre-defined regions of interest (whole cell body), segmented using another pipeline (https://github.com/bgraedel/leishmania-models.git)



## macro\_segmentation\_intensity\_measurement is used for segmenting the regions of interest where the pH biosensor is expressed, using a trainable weka segmentation. The algorithm should be trained prior to image analysis using this macro.


### For further details please see the comments in the script.

