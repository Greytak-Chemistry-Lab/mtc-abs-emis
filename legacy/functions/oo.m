function out=oo(varargin)
% DEPRECATED: load fluorescence data from Ocean Optics into new or existing qysetup struct
%
% OUT=OO(FILENAME,INPUT) Loads data from file(s) matching FILENAME and
% returns a vector of structures following QYSEUTP() template. If INPUT is
% supplied, the data is loaded into the appropriate fields of structure
% vector INPUT.  Raw data placed in raw, smoothed and baseline-corrected
% placed in cor. Captures measurement timestamp and integration time from
% file metadata in "extra.timevec", "extra.time", "extra.int_time_usec"
% fields.
%
% Is now a wrapper for emis_load for compatibility
%
% See also: qysetup emis_load

% XLIMITS=[];
XLIMITS=[400 900]; % data outside of these wavelength limits is discarded

if(nargin==2)
    out=emis_load(varargin{1},varargin{2},'instr','oo','xlimits',XLIMITS);
elseif(nargin == 1)
    out = emis_load(varargin{1},'instr','oo','xlimits',XLIMITS);
else
    error('Invalid number of input arguments.'); 
end

notify_abg('oo is now a wrapper for the updated emis_load function',2);
