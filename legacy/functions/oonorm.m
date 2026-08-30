function out=oonorm(varargin)
% DEPRECATED: load and normalize fluorescence data from Ocean Optics
%
% OUT=OONORM(DATA,[XLIMITS],[BOXWIDTH]) Accepts emission spectroscopy data in
% structure (or vector of structures) DATA in QYSEUTP() template. Emission
% data in RAW field is baseline subtracted and normalized to max value of
% 1, and normalized data is returned in COR field of output structure(s)
% OUT. XLIMITS optionally specifies wavelength limits over which
% normalization is to be performed, data outside these limits is cropped.
% BOXWITDH optionally specifies width (in pixels) of box average used to
% smooth data prior to normalization. Smoothed using "smoothvec". Optimized
% for data from Ocean Optics spectrometer.
%
% Is now a wrapper for emis_load for compatibility
%
% See also: qysetup emis_load

% XLIMITS=[];
XLIMITS=[400 900]; % data outside of these wavelength limits is discarded

if(nargin==2)
    out=emis_load(varargin{1},varargin{2},'instr','oo','xlimits',XLIMITS, ...
        'normalize',1);
elseif(nargin == 1)
    out = emis_load(varargin{1},'instr','oo','xlimits',XLIMITS,...
        'normalize',1);
else
    error('Invalid number of input arguments.'); 
end

notify_abg('oonorm is now a wrapper for the updated emis_load function',2);
