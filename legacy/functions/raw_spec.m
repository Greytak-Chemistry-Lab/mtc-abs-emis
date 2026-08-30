function out=raw_spec(varargin)
% DEPRECATED: load raw emission data into a qysetup structure
%
% OUT=RAW_SPEC(FILENAME,INPUT) Loads data from file(s) matching FILENAME and
% returns a vector of structures following QYSEUTP() template. If INPUT is
% supplied, the data is loaded into the appropriate fields of structure
% vector INPUT. 
%
% This function assumes each file contains one spectrum, with the
% wavelength column on the left, and attempts to auto-detect header lines
% with importdata
%
% Is now a wrapper for emis_load for compatibility
%
% See also qysetup emis_load

if(nargin == 2)
    out=emis_load(varargin{1},varargin{2},'instr','raw');  % we are updating existing INPUT data. copy it to out.
elseif(nargin==1)
    out=emis_load(varargin{1},'instr','raw');  % we need to make a new structure to populate with data
else
    error('Invalid number of input arguments.');
end

notify_abg('raw_spec is now a wrapper for the updated emis_load function',1);

