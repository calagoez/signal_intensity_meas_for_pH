//This macro is used for segmentation of an image, mean fluorescence intensity measurements of 2 channels and writing the ratio of these two values in a table. 
//It is created for pH measurements of subcellular organelles of interest using pHLuorin2 biosensor, but can be applied to other ratiometric biosensors as well.
//The macro requires a Weka classifier that should be trained prior to this image analysis. The classifier should be trained on images similar to the ones to be analyzed.

// ---------- User settings ----------
Dialog.create("Segmentation settings");
Dialog.addMessage("Select the trained Weka classifier. It must have been trained on images similar to the ones you analyze.");
Dialog.addFile("Classifier (.model):", "");
Dialog.addNumber("Channel used for segmentation (GFP):", 2); //This assumes GFP channel is the 2nd channel. Note that this is the denominator in the ratio.
Dialog.addNumber("DAPI channel:", 3); //This assumes DAPI channel (Ex: 395 nm, Em: 510 nm) is the 3rd channel. Note that this is the nominator value in the ratio.
Dialog.addNumber("Background (GFP channel):", 170); //background of the two channels should be determined based on fluorescence intensity from negative controls or cell-free areas in a FOV.
Dialog.addNumber("Background (DAPI channel):", 420);
Dialog.addNumber("Minimum particle size:", 0.1); //to be determined based on the size of segmented objects.
Dialog.addNumber("Wait for Weka to open (ms):", 5000); //to be determined based on computing power
Dialog.show();

classifierPath = Dialog.getString();
GFPChannel     = Dialog.getNumber();
DAPIChannel    = Dialog.getNumber();
bgGFP          = Dialog.getNumber();
bgDAPI         = Dialog.getNumber();
minSize        = Dialog.getNumber();
wekaWait       = Dialog.getNumber();

if (!File.exists(classifierPath) || !endsWith(classifierPath, ".model"))
	exit("Please select a valid Weka classifier (.model file).");

filedir    = getDirectory("Pick input folder");
output_dir = getDirectory("Pick output folder");
// -----------------------------------

myfiles_array = getFileList(filedir);
Table.create("Combined");
row = 0;

for (i = 0; i < myfiles_array.length; i++) {
	if (endsWith(myfiles_array[i], ".tif")) {
		open(filedir + myfiles_array[i]);
		ImageName = getTitle();
		roiManager("reset");

		Stack.setChannel(GFPChannel);
		run("Subtract...", "value=" + bgGFP);
		Stack.setChannel(DAPIChannel);
		run("Subtract...", "value=" + bgDAPI);

		Stack.setChannel(GFPChannel);
		run("Duplicate...", "duplicate channels=" + GFPChannel);

		run("Trainable Weka Segmentation");
		wait(wekaWait);
		call("trainableSegmentation.Weka_Segmentation.loadClassifier", classifierPath);
		call("trainableSegmentation.Weka_Segmentation.getResult");

		selectImage("Classified image");
		setAutoThreshold("Default dark no-reset");
		setOption("BlackBackground", true);
		run("Convert to Mask");
		run("Analyze Particles...", "size=" + minSize + "-Infinity exclude add");

		selectImage(ImageName);
		number_of_rois = roiManager("count");
		for (j = 0; j < number_of_rois; j++) {
			roiManager("Select", j);
			Stack.setChannel(DAPIChannel);
			getStatistics(area, meanDAPI);
			Stack.setChannel(GFPChannel);
			getStatistics(area, meanGFP);
			ratio = meanDAPI / meanGFP;

			Table.set("Image", row, ImageName, "Combined");
			Table.set("ROI", row, j + 1, "Combined");
			Table.set("Area", row, area, "Combined");
			Table.set("Mean_Ch" + DAPIChannel, row, meanDAPI, "Combined");
			Table.set("Mean_Ch" + GFPChannel, row, meanGFP, "Combined");
			Table.set("Ratio", row, ratio, "Combined");
			row++;
		}

		roiManager("deselect");
		roiManager("Save", output_dir + ImageName + ".zip");
		run("Close All");
	}
}

Table.save(output_dir + "pH_measurements.csv", "Combined");
