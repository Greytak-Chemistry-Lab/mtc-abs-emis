function varargout=uvscatter(data,varargin)
% attempt to correct uvvis spectra for Rayleigh scattering
%
% Assumes that your molecules/QDs of interest are transparent beyond some
% wavelength, and that measured absorbance there is due to Rayleigh
% scattering (from particles much smaller than the wavelength of light,
% absorbance varying with wl^4) plus a constant offset. The spectrum
% within BASELIMITS ([lo hi]) is fit with such a function, and the
% absorption spectrum predicted by that fit over all wavelengths is
% subtracted from your input data. Use with caution!! Any use of this
% function must be explicitly described when presenting your data to
% anyone, since you will need to justify interpretation of background as
% due to Rayleigh scattering. 
% clean_spectrum=uvscatter(data,[650 800]) ... get spectrum only
% [clean_spectrum,base,rayleigh]=uvscatter(data,[650 800]) ... get params
%
% See also: qysetup uvvis uvbase uvdiff

if(nargin==2)
    baselimits=varargin{1};
else
    baselimits=[700 850];
end

%parameters
%wl_path=fullfile(myroot,my_wl_path);

%initialize
%wl=getfield(load(wl_path),'wl');
wl=data(1).abs_wl;
out=data;

%setup
baselimpix=[dsearchn(wl,baselimits(1)) dsearchn(wl,baselimits(2))];

%do it
for(i=1:length(data))
    myerror=@(x) norm( data(i).abs(baselimpix(1):baselimpix(2)) - ...
        ( x(1) ...
        + ( x(2)^4 )*( [data(i).abs_wl(baselimpix(1):baselimpix(2))].^-4 ) ));
    mysolution=[0 300];
    [mysolution,normerror]=fminsearch(@(x) myerror(x),mysolution);
    data(i).base=mysolution(1);
    data(i).scatter_wl=mysolution(2);
    out(i).abs=data(i).abs - ...
        ( data(i).base ...
        + ( data(i).scatter_wl^4*[data(i).abs_wl].^-4 ) );
end

qyupdate(out);
varargout{1}=out;
varargout{2}=[data.base];
varargout{3}=[data.scatter_wl];

