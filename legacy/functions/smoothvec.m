function out=smoothvec(data,span)
% DEPRECATED: filter data with 1D boxcar average: now wrapper for Matlab 'smooth'
%
% OUT=smoothvec(DATA,SPAN) 
% DATA is a vector, SPAN is an integer boxcar width, or floating-point
% fraction of data length.
% OUT is always returned as a column vector
%
% This function previously implemented a boxcar average by running the
% Matlab 'filter' command forwards and backwards. Similar behavior is
% achieved with Matlab 'smooth' with the same SPAN and the default 'moving'
% method. More advanced smoothing can be achieved using 'smooth' with the
% 'loess' method, using a somewhat larger SPAN value (try 7). 
% see also: smooth smoothdata

out=smooth(data,span,'moving');

% ensure column vector: this is normal behavior of smooth anyway
out=reshape(out,length(out),1); 

notify_abg('smoothvec is deprecated: consider using Matlab smooth',2);

% [m n]=size(data); % m is rows (first dimension), n is columns
% 
% if(m==1)  % they gave us a row vector: flip it!
%     data=reshape(data,n,m);
% end
% 
% % we now filter along the first dimension (rows)
% 
% b=ones([span,1])/span;
% a=1;
% 
% % pad with flat regions at each end
% top_pad=ones(span,1)*data(1,:);
% bottom_pad=ones(span,1)*data(end,:);
% 
% padded_data=[top_pad ; ...
%     data ; ...
%     bottom_pad ];
% 
% 
% filtered_data=flipud(filter(b,a,flipud(filter(b,a,padded_data))));
% 
% out=filtered_data((span+1):(end-span),:);
% 
% if(m==1)  % if they gave us a row vector, make output row vector also
%     out=reshape(data,m,n);
% end

