function varargout=uvoffset_vQD(varargin)
% OUT=UVOFFSET(DATA,CONST_OFFSET,[XLIMITS]) plots absorbance
% curves from qysetup structure vector DATA. CONST_OFFSET is a value, in
% absorbance units, used to offset successive spectra in DATA. XLIMITS may be
% specified, otherwise default values are used.
% PLEASE, DO NOT CHANGE THIS FUNCTION. I AM USING IT IN SCRIPTS - MOINUL

% parameters
XLIMITS_DEFAULT=[200 900];

% initialization
data=varargin{1};
if( nargin < 2 )
    error('Must specify offset value!');
    return
end
const_offset=varargin{2};
TEXT_POS=0.85; % 0.8=80% to the right side of the plot
TEXT_OFFSET=0.4*abs(const_offset);

if(nargin >=3)
    xlimits=varargin{3};
else
    xlimits=XLIMITS_DEFAULT;
end

% make a copy of the data we were given
data_offset=data;
% add an offset to the absorbance values in each spectrum
for i=1:length(data_offset)
    data_offset(i).abs=data_offset(i).abs+(i-1)*const_offset;
end

% call qyupdate so that absf function handle will work
qyupdate(data_offset)

% establish appropriate y scale 
ylimits(1:2)=0;
for i=1:length(data_offset)
ylimits(2)=max([ylimits(2) max(data_offset(i).absf(xlimits(1):xlimits(2)))]);
ylimits(1)=min([ylimits(1) min(data_offset(i).absf(xlimits(1):xlimits(2)))]);
end
% give a little space above and below
ylimits(1)=ylimits(1)-0.02*(ylimits(2)-ylimits(1));
% disp(ylimits)
ylimits(2)=ylimits(2)-0.05*(ylimits(2)-ylimits(1));

for i = 1: length(data_offset)
    hold all
    plot(data_offset(i).abs_wl,data_offset(i).abs, 'LineWidth',2);
    text_wl=xlimits(1)+TEXT_POS*(xlimits(2)-xlimits(1));
    text_y = (data_offset(i).abs(dsearchn(data_offset(i).abs_wl,text_wl)))+TEXT_OFFSET;
    out.texthandles(i)=text(text_wl,text_y,data_offset(i).absfile);
    xlim (xlimits)
end

% axis and labels
set(gca,'FontSize',20);
ax=gca;
set(gca,'xlim',xlimits);
set(gca,'ylim',ylimits);
set(gca,'box','on')
set(ax,'yticklabel',[]) %to remove y axis tick label
% set(ax,'xticklabel',[]) %to remove x axis tick label
ax.LineWidth=1;
xlabel('Wavelength / nm');

if(nargout>0)
    varargout{1}=out;
end


