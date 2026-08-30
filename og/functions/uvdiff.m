function out=uvdiff(data1,data2)
% subtracts qysetup structure(s) data2 from data1. 
% 
% If same number of structures in each argument, do pairwise subtraction.
% If data2 is asingle spectrum, it is subtracted from every spectrum in
% data1. wavelength points are taken from data1 in each case
%
% See also: qysetup uvvis uvsum uvbase 

out=data1;

% do it -- case for data1 and data2 are equal lengths
if(length(data1)==length(data2))
    for(i=1:length(out))
       out(i).abs=data1(i).abs-data2(i).absf(data1(i).abs_wl);
    end
elseif(length(data2)==1) % if data2 is a single spectrum
    for(i=1:length(out))
       out(i).abs=data1(i).abs-data2.absf(data1(i).abs_wl);
    end
else
    error('data2 should be single, or same size as data1.');
end

qyupdate(out);
