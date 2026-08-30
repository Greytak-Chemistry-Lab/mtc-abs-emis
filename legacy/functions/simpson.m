function a=simpson(x,y)
% DEPRECATED: a wrapper for Matlab built-in trapz, retained for compatibility
%
% Simpson's rule is a method for finding the area under an interpolated
% curve and is a good approach for integration of discrete data. This
% historical function simpson.m actually implements a simpler approach
% using linear interpolation (trapezoidal rule) that Andrew's math teacher
% called Simpson's rule. However, it turns out Matlab already has an
% implementation of this called trapz
% 
% A=SIMPSON(X,Y) Returns trapezoidal-rule integral of Y(X)dX
% X values do not need to be evenly spaced

a=trapz(x,y);

notify_abg('simpson.m is unneeded: use trapz in its place.',3);

% x=reshape(x,length(x),1);
% y=reshape(y,length(y),1);
% 
% x=diff(x);
% y=(y(1:end-1)+y(2:end))/2;
% a=sum(x.*y);

