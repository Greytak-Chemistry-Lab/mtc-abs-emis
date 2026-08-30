function out=uvvis_oo(varargin)
% DEPRECATED: load absorbance data from Ocean Optics Spectrasuite
% 
% Is now a wrapper for uvvis for compatibility
% See also: qysetup uvvis

if(nargin==2)
    out=uvvis(varargin{1},varargin{2},'oo');
elseif(nargin == 1)
    out = uvvis(varargin{1},'oo');
else
    error('Invalid number of input arguments.'); 
end

notify_abg('uvvis_oo is now a wrapper for the updated uvvis function',2);
