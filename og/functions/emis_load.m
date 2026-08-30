function out=emis_load(varargin)
% load fluorescence (intensity) data into new or existing qysetup struct
%
% OUT=emis_load(FILENAME,INPUT) 
% OUT=emis_load(___,Name,Value) 
% currently supported 'instr' values='pembroke', 'oo', 'raw'
%
% Loads one or more spectra from (depending on format) a single file, or
% multiple files matching FILENAME, and returns a vector of structures
% following QYSETUP() template. If INPUT is supplied, the data is loaded
% into the appropriate fields of structure vector INPUT.  Raw data is
% placed in 'raw' field. Smoothed and baseline-corrected data, depending on
% options, is placed in 'cor' field. Captures measurement timestamp and
% integration time from file metadata in "extra.timevec", "extra.time"
% (elapsed time in seconds from first spectrum), "extra.int_time_usec"
% fields. (This will replace any pre-existing absorption metadata).
%
% out.emis_wl - emission wavelengths for each spectrum clipped to XLIMITS
% out.raw - raw emission data clipped to XLIMITS
% out.cor - smoothed and baseline-corrected (or minimum-subtracted) emission
% 
% Name-Value pairs
% instr: string to choose available instrument
% xlimits: [LOW HIGH] low and high wavelength limits in nm, [] = none (def.)
% boxwidth: integer, span for loess smoothing in pixels, 0 for none, def=7
% baseline: 'min' (default), 'blue', or 'none'
% normalize - 0 (default) = don't normalize, 1 = normalize to max of 1
%
% if no 'instr' specified, uses (or prompts to set) 'default_emis_instr'
% preference. To clear:
% rmpref('greytaklab','default_emis_instr')
%
% See also: qysetup uvvis

% NOTE: These defaults could be associated with preferences in the future
boxwidth=7; % width of loess filter used to smooth data, in pixels
% xlimits=[400 900]; % data outside of these wavelength limits is discarded
xlimits=[]; % empty xlimits means don't cut anything
baseline_mode='min';
normalize_flag=0;

my_instrument='none';
instruments_available = {'pembroke', 'oo', 'raw'};
option_names={};
option_values={};

if(mod(nargin,2) == 0)
    % even number of arguments: INPUT must have been given
    filename=varargin{1};
    if(isstruct(varargin{2}))
        out=varargin{2};
    else
        error('Invalid arguments');
    end
    if(nargin>=4)
        option_names={ varargin{3:2:end} };
        option_values={ varargin{4:2:end} };
    end
else
    % no input qysetup structure: create one
    filename=varargin{1};
    out=qysetup;
    if(nargin>=3)
        option_names={ varargin{2:2:end} };
        option_values={ varargin{3:2:end} };
    end
end

% disp(option_names)
% disp(option_values)


for(k=1:length(option_names))
%    fprintf('Option %s, Value %s \n',option_names{k}, option_values{k} );
    switch option_names{k}
        case 'instr'
            my_instrument = option_values{k}; % Get the specified instrument type
            if ~ismember(my_instrument, instruments_available)
                error('Invalid instrument type specified. Available options are: %s', strjoin(instruments_available, ', '));
            end
        case 'xlimits'
            xlimits=option_values{k};
            notify_abg(sprintf('xlimits=[%f %f]',xlimits(1),xlimits(2)),1);
        case 'boxwidth'
            boxwidth=option_values{k};
            notify_abg(sprintf('loess filter span=%d',boxwidth),1);
        case 'baseline'
            baseline_mode=option_values{k};
            notify_abg(sprintf('baseline_mode=%s',baseline_mode),1);
        case 'normalize'
            if(option_values{k}~=0)
                normalize_flag=1;
            end
            notify_abg('will normalize corrected data',1);           
        otherwise
            warning('Ignoring unknown option %s',option_names{k});
    end
end

% watch out for bad qysetup structs passed as INPUT
try
    test=qysetup;
    test=[out test];
catch 
    error('Incompatible fields in INPUT structure: try qyupdate?')
end
clear test

if(strcmp(my_instrument,'none')==1)
    if(ispref('greytaklab','default_emis_instr'))
        % try using saved instrument preference
        my_instrument=getpref('greytaklab','default_emis_instr');
        notify_abg(sprintf('Using default "%s" format from greytaklab "default_emis_instr" preference.',my_instrument),1);
    end
    if ~ismember(my_instrument, instruments_available)
        % This will bring up a dialog box to choose a format if
        % none was specified or the saved preference was invalid.
        % If the user clicks the "Do not show again" box it will save
        % the name of the button they press as the new "uvvis" preference
        my_instrument=uigetpref('greytaklab','default_emis_instr', ...
            'Choose emission instrument', ...
            'Specify emission data format:', ...
            instruments_available);
    end
end

%%%%%%%%%%%%%%%%%%%%% Actual business starts here
switch my_instrument
    case 'pembroke'
        % Grab metadata
        HEADERLINES=10;
        if(isfile(filename))
            myfile=fopen(filename);
        else
            error(['No such file ' filename]);
        end
        [~, basename, ~]=fileparts(filename);
        for(k=1:HEADERLINES)
            trash=fgetl(myfile); % this is how we skip header lines
        end
        all_names=fgetl(myfile);
        all_dates=split(fgetl(myfile));
        all_int_time=split(fgetl(myfile));
        % all_dates=all_dates{2:end};
        fclose(myfile);
        
        % process the spectrum names
        parts = strsplit(all_names, '\t');
        parts = parts(2:end); % discarding 'Name:'
        spectrum_name_str = string(parts);
        
        start_time=datevec(all_dates{2},'yyyy-mm-ddTHH:MM:ss.fff');
        for(j=1:length(all_dates)-1)
            thistimevec=datevec(all_dates{j+1},'yyyy-mm-ddTHH:MM:ss.fff');
            elapsedtime(j)=etime(thistimevec,start_time);
            int_time_usec(j)=1e6*str2num(all_int_time{j+1});
        end
        
        % Grab actual data
        HEADERLINES=23;
        mydata=getfield(importdata(filename,'\t',HEADERLINES),'data');
        % disp(files(i).date)
        % datestr(thisfiletime)
        emis_wl=mydata(:,1);
        mydata=mydata(:,2:end);
        
        % load into fields
        for(j=1:length(elapsedtime))
%             out(j).emisfile=[basename ':' char(spectrum_name_str(j))];
            out(j).emisfile=[ char(spectrum_name_str(j)) ];
            out(j).emis_wl=emis_wl;
            out(j).raw=mydata(:,j);
            out(j).cor=mydata(:,j);
            out(j).extra.timevec=datevec(all_dates{j+1},'yyyy-mm-ddTHH:MM:ss.fff');
            out(j).extra.time=elapsedtime(j);
            out(j).extra.int_time_usec=int_time_usec(j);
        end 
        % end of pembroke
    case 'oo'
        % Ocean Optics spectrasuite output: load from a series of files
        files=dir(filename);                    
        n=length(files);
                
        for(i=1:n)
            notify_abg(files(i).name) % display filename if desired for testing purposes
            data=getfield(importdata(files(i).name),'data');
            [~, basename, ~]=fileparts(files(i).name);
            out(i).emisfile=basename;
            out(i).emis_wl=data(:,1);
            out(i).raw=data(1:length(out(i).emis_wl),2);
            out(i).cor=out(i).raw;
            
            %  get timestamp and integration time from file header
            textdata=getfield(importdata(files(i).name),'textdata');
            thisfiletime=datevec(textdata{3}([11:34])); % locations for Spectrasuite data
            int_time_usec=sscanf(textdata{9},'Integration Time (usec): %d');
            
            out(i).extra.timevec=thisfiletime;
            out(i).extra.time=etime(thisfiletime,out(1).extra.timevec);
            out(i).extra.int_time_usec=int_time_usec;
            
            % get timestamp from file modified date
            % thisfiletime=datevec(files(i).date);
            % out(i).extra.timevec=thisfiletime;
            % out(i).extra.time=etime(thisfiletime,out(1).extra.timevec);
            
            % disp(files(i).date)
            % datestr(thisfiletime)
        end 
        % end of oo
    case 'raw'
        % Load "raw spectrum" from files matching 'filename', one per file,
        % attempting to use importdata to auto detect header lines
        files=dir(filename);                    
        n=length(files);
        
        for(i=1:n)
            notify_abg(['Raw spec loading file ' files(i).name]);
            try
                data=getfield(importdata(files(i).name),'data');
            catch
                try 
                    data=importdata(files(i).name);
                catch
                    error('Failed to find data');
                end
            end
            [~, basename, ~]=fileparts(files(i).name);
            out(i).emisfile=basename;
            out(i).emis_wl=data(:,1);
            out(i).raw=data(1:length(out(i).emis_wl),2);
            out(i).cor=out(i).raw;
        end
        % end of 'raw'
    otherwise
        warning('Selected instrument format is not implemented yet.')
end

% now apply desired correction / cleanup options

for(i=1:length(out))
    % copy to 'cor' field for 'corrected' data
    raw=out(i).raw;
    cor=out(i).raw;
    emis_wl=out(i).emis_wl;
    
    % apply smoothing filter to copy
    if(boxwidth>0)
        cor=smooth(raw,boxwidth,'loess');
    end
    out(i).cor=cor;

    % retain only values within desired range in the original structure
    if(~isempty(xlimits))
        wl=out(i).emis_wl;
        xlimpix=[dsearchn(wl,xlimits(1)) dsearchn(wl,xlimits(2))]; 
        notify_abg(sprintf('xlimpix %d %d',xlimpix(1),xlimpix(2)),0);
        out(i).raw=[];   
        out(i).raw=raw(xlimpix(1):xlimpix(2));
        out(i).cor=[];
        out(i).cor=cor(xlimpix(1):xlimpix(2));
        out(i).emis_wl=[];
        out(i).emis_wl=emis_wl(xlimpix(1):xlimpix(2));
    end
       
    % subtract minimum value for corrected data
    switch baseline_mode
        case 'min'
            out(i).cor=out(i).cor-min(out(i).cor); % subtract minimum value
        case 'blue'
            out(i).cor=out(i).cor-out(i).cor(1); % subtract short wavelength value
    end
    
    % normalize to max value of 1 for corrected data, if selected
    if(normalize_flag==1)
        out(i).cor=out(i).cor/max(out(i).cor);
    end
           
end

% this updates function handles ... note that corf will point to the
% corrected data
qyupdate(out);

end

