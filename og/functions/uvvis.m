function out=uvvis(varargin)
% load UV-vis absorbance data into new or existing qysetup structure
%
% OUT=uvvis(FILENAME,[INPUT],['instr']) 
% 
% Updates struct vector INPUT with absorption data from one of several
% instruments.
% supported 'instr' values: 'thermo', 'pembroke', 'oo', 'cary'
% 
% Without INPUT specified, QYSETUP() is called to create a new
% structure vector of the proper length. With INPUT specified, the length
% of the INPUT structure is not checked against the number of input
% spectra.
% 
% The spectrometer type 'instr' can be specified with and input argument.
% If no 'instr' specified, uses (or prompts to set) 'default_uvvis_instr'
% preference. To clear: 
% rmpref('greytaklab','default_uvvis_instr')
% 
% No baseline correction is done on the output. This function could be
% extended to give some options for correction or smoothing through
% name-value pairs.
%
% See also: qysetup uvplot raw_spec

my_instrument='none'; % a fake value to indicate if no option has been passed
instruments_available = {'thermo', 'pembroke', 'oo', 'cary'};

% see how we were called
if(nargin==1)
    % no INPUT or instr string
    filename=varargin{1};
    out=qysetup;
elseif(nargin==2)
    filename=varargin{1};
    input2=varargin{2};
    if(isstruct(input2))
        % second argument appears to be an existing qysetup structure
        notify_abg('You passed a structure as the second argument',0);
        out=input2;
    elseif(ischar(input2))
        % second argument appears to be an existing qysetup structure
        notify_abg('You specified an instrument as the second argument',0);
        out=qysetup;
        if(ismember(input2,instruments_available))
            my_instrument=input2;
        else
            error('Invalid instrument type specified. Available options are: %s', strjoin(instruments_available, ', '));
        end
    else 
        error('Incorrect input format')
    end
elseif(nargin==3 && isstruct(varargin{2}) && ischar(varargin{3}))
    % all arguments
    filename=varargin{1};
    out=varargin{2};
    my_instrument=varargin{3};
else
    error('Incorrect input format')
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
    if(ispref('greytaklab','default_uvvis_instr'))
        % try using saved instrument preference
        my_instrument=getpref('greytaklab','default_uvvis_instr');
        notify_abg(sprintf('Using default "%s" format from greytaklab "default_uvvis_instr" preference.',my_instrument),0);
    end
    if ~ismember(my_instrument, instruments_available)
        % This will bring up a dialog box to choose a format if none was
        % specified or the saved preference was invalid. If the user clicks
        % the "Do not show again" box it will save the name of the button
        % they press as the new "default_uvvis_instr" preference
        my_instrument=uigetpref('greytaklab','default_uvvis_instr', ...
            'Choose absorbance instrument', ...
            'Specify absorbance data format:', ...
            instruments_available);
    end
end

notify_abg(sprintf('Loading from %s format',my_instrument),1);

%%%%%%%%%%% now actually do it
switch my_instrument
    case 'thermo'
        % Thermo Evolution Array uvvis data exported in .csv format
        % We load from one file, that is presumed to contain one or more
        % spectra.
        if(exist(filename,'file'))
            A=importdata(filename);
            data=A.data;
            textdata=A.textdata;
            colheaders=A.colheaders;
        
            abs_wl=data(:,1);
            [pathstring basename ext]=fileparts(filename);
        
            for(j=1:size(data,2)-1)
            %   out(i).absfile=basename; ... to save only filename
               out(j).absfile=colheaders{j+1}; ... to save only column header
            %   out(j).absfile=[basename ':' colheaders{j+1}]; ... to save both
               out(j).abs_wl=data(:,1); 
               out(j).abs=data(:,j+1);
            end
        else
            error('File %s not found!\n',filename);
        end
    case 'oo'
        % Files saved by ocean optics Spectrasuite. Here, each spectrum is
        % in its own file. We will also collect time information based on
        % the metadata in the file (alternate method using filesystem time
        % stamp is commented out).
        files=dir(filename);                    
        n=length(files);
        
        for(k=1:n)
            % display filename if desired for testing purposes
            notify_abg(sprintf('Loading %s',files(k).name),1) 
            data=getfield(importdata(files(k).name),'data');
            [~, basename, ~]=fileparts(files(k).name);
            out(k).absfile=basename;
            out(k).abs_wl=data(:,1);
            out(k).abs=data(:,2);
            
            %  get timestamp and integration time from file header
            textdata=getfield(importdata(files(k).name),'textdata');
            thisfiletime=datevec(textdata{3}([11:34])); % locations for Spectrasuite data
            int_time_usec=sscanf(textdata{9},'Integration Time (usec): %d');
            
            out(k).extra.timevec=thisfiletime;
            if(k==1)
                firstfiletime=thisfiletime;
            end
            out(k).extra.time=etime(thisfiletime,firstfiletime);
            out(k).extra.int_time_usec=int_time_usec;
            
            % get timestamp from file modified date
            % thisfiletime=datevec(files(i).date);
            % out(i).extra.timevec=thisfiletime;
            % out(i).extra.time=etime(thisfiletime,out(1).extra.timevec);           
            notify_abg(files(k).date,0);
            % datestr(thisfiletime)
            
            fprintf(2,'.');
        
        end
    case 'cary'
        % Agilent Cary 5000 uvvis data exported in .csv format
        % We load from one file, that is presumed to contain one or more
        % spectra.
        if(exist(filename,'file'))
            A=importdata(filename);
            data=A.data;
            data=data(find(~isnan(data(:,2))),:); % cut extraneous metadata below
            textdata=A.textdata;
            %     colheaders=A.colheaders;
            colheaders=strsplit(A.textdata{1,1},',');
            colheaders={ colheaders{[1:(size(data,2)/2)]} };
        
            %     abs_wl=data(:,1);
            [pathstring basename ext]=fileparts(filename);
            

            for(j=1:length(colheaders))
            %     out(i).absfile=basename; ... to save only filename
               out(j).absfile=colheaders{j}; ... to save only column header
            %   out(j).absfile=[basename ':' colheaders{j}]; ... to save both
               out(j).abs_wl=data(:,(2*(j-1))+1); 
               out(j).abs=data(:,(2*(j-1))+2);
            end
        else
            error('File %s not found.',filename);
        end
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
        abs_wl=mydata(:,1);
        mydata=mydata(:,2:end);
        
        % load into fields
        for(j=1:length(elapsedtime))
            out(j).absfile=[ char(spectrum_name_str(j)) ];
%             out(j).absfile=[basename ':' char(spectrum_name_str(j))];
            out(j).abs_wl=abs_wl;
            out(j).abs=mydata(:,j);
            out(j).extra.timevec=datevec(all_dates{j+1},'yyyy-mm-ddTHH:MM:ss.fff');
            out(j).extra.time=elapsedtime(j);
            out(j).extra.int_time_usec=int_time_usec(j);
        end 
        % end of pembroke
end


% update to provide function handles
qyupdate(out);

