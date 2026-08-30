function out=uvvis_agilent(varargin)
% load UV-vis absorbance data into new or existing qysetup structure (Agilent diode-array)
%
% OUT=uvvis_agilent(FILENAME,[INPUT]) (FILENAME = 'filename.CSV' - for a
% single data && '*.CSV' - for a series of data ) Updates struct vector
% INPUT with absorption data from a single as well as a series of .CSV
% absorption files saved by Agilent diode-array spectrophotometer; without
% INPUT specified, QYSETUP() is called to create a new structure vector of
% the proper length.
%
% See also: uvvis
% TODO: this function is created by Moinul on 4/23/2024 - any improvement will be appreciated

if(nargin == 2)
    out=varargin{2};
else
    out=qysetup;
end

filename=varargin{1};
  
files = dir(filename);

for i = 1:length(files)

    tic % to calculate elapsed time

    rawdata=importdata(files(i).name);
    % exactring abs and wavelength value
    out(i).abs_wl=rawdata.data(:,1);
    out(i).abs=rawdata.data(:,2);

    % uncomment below if you want file name as absfile
    file_name = files(i).name;
    % if your file has an extension as 1.CSV at the end, uncomment below line
    file_name = strrep(file_name, '1.CSV', '');  % Replace '1.CSV' with an empty string
    % if you only want to remove '.CSV' extension, uncomment below line
    % file_name = strrep(file_name, '.CSV', '');  % Replace '1.CSV' with an empty string
    out(i).absfile = file_name;

    % to display data loading time 
    elapsedTime = toc; % Stop the timer
    loading_time = ((length(files)-i)*elapsedTime)/60;
    fprintf([' ... data loading time remaing ' num2str(loading_time,'%.3f') ' minutes' '\n']);
end

qyupdate(out);
