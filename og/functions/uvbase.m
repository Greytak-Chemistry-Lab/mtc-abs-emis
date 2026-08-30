function out=uvbase(varargin)
% Apply baseline correction (subtract a constant) from absorbance data
%
% uvbase(input,[baselimits]) input is a qysetup structure or structure array with existing abs data 
% baselimits is a vector [lo hi] with wavelength limits for baseline avg For each element in input, the average
% 
% Absorbance within these limits is subtracted from the values at all
% wavelengths. Default baselimits [750 850] defined below.
% See also: qysetup uvvis uvdiff uvnorm
% NOTE: could consider preference setting for default baseline limits

data=varargin{1};
if(nargin==2)
    baselimits=varargin{2};
else
    baselimits=[750 850];
    notify_abg(sprintf('Using default baseline limits [%d %d]',baselimits(1),baselimits(2)),3);
end

%parameters
%wl_path=fullfile(myroot,my_wl_path);

%initialize
%wl=getfield(load(wl_path),'wl');

out=data;

%setup


%do it
for(i=1:length(data))
    wl=data(i).abs_wl;
    baselimpix=[dsearchn(wl,baselimits(1)) dsearchn(wl,baselimits(2))];
    data(i).base=mean(data(i).abs(baselimpix(1):baselimpix(2)));
    out(i).abs=data(i).abs-data(i).base;
end

qyupdate(out);
