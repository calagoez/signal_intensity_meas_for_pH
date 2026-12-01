//This macro is used for applying the ROIs extracted beforehand to an image, mean fluorescence intensity measurements of 2 channels and writing the ratio of these two values in a table. 
//It is created for pH measurements of the cytosol (in the whole cell body) in Leishmania using pHLuorin2 biosensor, but can be applied to other ratiometric biosensors as well.
//The macro requires a segmentation script to be applied to the images prior to this image analysis.


// Choose input folder containing the images, and output folder for results.
filedir = getDirectory("Pick input folder");
output_dir = getDirectory("Pick output folder");

myfiles_array = getFileList(filedir);
setBatchMode(true);

run("Set Measurements...", "area mean redirect=None decimal=3");

// Combined results table
Table.create("Combined");
row = 0;

for (i = 0; i < myfiles_array.length; i++) {
    if (!endsWith(myfiles_array[i], ".tif")) continue;

    pathfile = filedir + myfiles_array[i];
    baseName = File.getNameWithoutExtension(pathfile);
    roiPath = filedir + baseName + "_C1.leishmania-cellpose-body-rois.zip"; //note that the upstream segmentation tool names the ROIs "image name + _C1.leishmania-cellpose-body-rois-zip"

    if (!File.exists(roiPath)) {
        print("No ROI found for: " + myfiles_array[i]);
        continue;
    }

    open(pathfile);
    ImageName = getTitle();

    roiManager("reset");
    roiManager("Open", roiPath);
    n_rois = roiManager("count");

    for (j = 0; j < n_rois; j++) {
        roiManager("Select", j);

        Stack.setChannel(3);
        getStatistics(area, meanCh3); //Ch3 is assumed to be Ex: 395 nm, Em: 510 nm

        Stack.setChannel(2);
        getStatistics(area, meanCh2); //Ch2 is assumed to be GFP channel (Ex: 475 nm, Em: 510 nm)

        ratio = meanCh3 / meanCh2;

        Table.set("Image", row, ImageName, "Combined");
        Table.set("ROI", row, j + 1, "Combined");
        Table.set("Area", row, area, "Combined");
        Table.set("Mean_Ch3", row, meanCh3, "Combined");
        Table.set("Mean_Ch2", row, meanCh2, "Combined");
        Table.set("DAPI/GFP", row, ratio, "Combined");
        row++;
    }

    roiManager("Deselect");
    close("*");   // closes images only, leaves tables alone
}

Table.update("Combined");
Table.save(output_dir + "pH_measurements.csv", "Combined");
setBatchMode(false);
print("Done. Saved " + row + " measurements.");
