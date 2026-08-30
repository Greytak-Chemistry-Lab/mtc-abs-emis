function out=uvscale(data,coeff)
% multiplies absorbance data in qysetup structure(s) by specified value(s)
%
% data is a qysetup structure, or vector of structures. coeff is either a
% scalar value to use for all data, or a vector of coefficients the same
% length as data, to be applied to each respectively.
%
% See also: qysetup uvvis uvsum uvdiff

out=data;

if(length(coeff)==1)
    coeff=coeff*ones(size(data));
end

if(length(coeff)==length(data)) 
    for(i=1:length(out))
       out(i).abs=coeff(i).*out(i).abs;
    end
else
    error('Wrong size of coefficient array')
end

qyupdate(out);

