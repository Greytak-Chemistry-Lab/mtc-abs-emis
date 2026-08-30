%% Using emis_load.m to load data from a file with many spectra
inputfolder=fullfile(getpref('greytaklab','customtoolboxpath'),'mtc-abs-emis-test/og', ...
    'example_data','pembroke_avenir_aris_spectrometer');
inputfile='room_light_intensity_2025-12-19-15.52.22-auto-saved.spz';
% this file contains a series of spectra of fluorescent room light emission
test=emis_load(fullfile(inputfolder,inputfile),'instr','pembroke','boxwidth',21,'baseline','none');
%% plot raw spectra
plot(test(1).emis_wl,[test(11:25).raw],'k')
xlim([400 800])
ylim([0 40])
%% plot "corrected" spectra
hold on
plot(test(1).emis_wl,[test(11:25).cor],'Color','b','LineWidth',2)
xlim([400 800])
ylim([0 40])
hold off