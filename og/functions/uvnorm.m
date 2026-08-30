function data=uvnorm(data,wavelength)
% normalize absorbance data in qysetup structure(s) at spec'd wavelength
%
% OUT=UVNORM(DATA,WAVELENGTH) Updates qysetup struct vector DATA by scaling
% data in abs field of each element such that abs=1 at the specified
% (scalar) wavelength WAVELENGTH in nm.
% Note: now ensures that interpolated value at wavelength will be 1, rather
% than relying on nearest data point.
% See also: qysetup uvvis uvscale

% initialize
%wl_path=fullfile(myroot,my_wl_path);
%wl=getfield(load(wl_path),'wl');

% do it
for(i=1:length(data))
%     wl=data(i).abs_wl;
%     wlpix=dsearchn(wl,wavelength);
%     data(i).abs=data(i).abs*(1/data(i).abs(wlpix));
    data(i).abs=data(i).abs*(1/data(i).absf(wavelength));
end

qyupdate(data);
