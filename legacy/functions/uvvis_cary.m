function out=uvvis_cary(varargin)
% DEPRECATED: loading Cary5000 CSV format absorbance data
% 
% Is now a wrapper for uvvis for compatibility 

if(nargin==2)
    out=uvvis(varargin{1},varargin{2},'cary');
elseif(nargin == 1)
    out = uvvis(varargin{1},'cary');
else
    error('Invalid number of input arguments.'); 
end

notify_abg('uvvis_cary is now a wrapper for the updated uvvis function',1);
