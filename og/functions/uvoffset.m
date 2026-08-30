function varargout=uvoffset(varargin)
% plots a series of uvvis spectra with a constant vertical offset applied
%
% OUT=UVOFFSET(DATA,CONST_OFFSET,[FIGHANDLE],[XLIMITS]) plots absorbance
% curves from qysetup structure vector DATA. CONST_OFFSET is a value, in
% absorbance units, used to offset successive spectra in DATA. FIGHANDLE
% may be specified, otherwise it is obtained from GCF. XLIMITS may be
% specified, otherwise default values are used. Returns structure
% containing handle to the figure created.
% See also: qysetup uvvis uvplot uvsum uvbase
% NOTE: We should consider adding this functionality into regular uvvis
% NOTE: and/or harmonizing options and defaults between them.

% parameters
XLIMITS_DEFAULT=[200 900];

% initialization
data=varargin{1};
if( nargin < 2 )
    error('Must specify offset value!');
    return
end
const_offset=varargin{2};
TEXT_POS=0.8; % 0.8=80% to the right side of the plot
TEXT_OFFSET=0.4*abs(const_offset);
if(nargin >= 3)
    myfig=varargin{3};
    if(length(myfig)==1)
        out.fighandle=figure(myfig);
%         clf;
    end
else
    out.fighandle=gcf;
end
if(nargin >=4)
    xlimits=varargin{4};
else
    xlimits=XLIMITS_DEFAULT;
end

if(nargin >=5)
    el_rate=varargin{5};
end

% old ways to get wavelength data -- deprecated
% wl=getfield(load(wl_path),'wl');
% wl=data(1).abs_wl;

% baseline correction -- generally not used since we can't assume which
% range is appropriate to establish baseline
% data=uvbase(data);

% make a copy of the data we were given
data_offset=data;
% add an offset to the absorbance values in each spectrum
for(i=1:length(data_offset))
    data_offset(i).abs=data_offset(i).abs+(i-1)*const_offset;
end
% call qyupdate so that absf function handle will work
qyupdate(data_offset)

% establish appropriate y scale 
ylimits(1:2)=0;
for(i=1:length(data_offset))
ylimits(2)=max([ylimits(2) max(data_offset(i).absf(xlimits(1):xlimits(2)))]);
ylimits(1)=min([ylimits(1) min(data_offset(i).absf(xlimits(1):xlimits(2)))]);
end
% give a little space above and below
ylimits(1)=ylimits(1)-0.05*(ylimits(2)-ylimits(1));
% disp(ylimits)
ylimits(2)=ylimits(2)+0.05*(ylimits(2)-ylimits(1));

% do it

% comment out new figure commands; we'll use existing current axes... allows
% uvplot to be used in subplot() environments 
% out=figure(myfig);clf;
% axes();
hold all;
text_wl=xlimits(1)+TEXT_POS*(xlimits(2)-xlimits(1));

for(i=1:length(data_offset)) 
    data_offset(i).absfile=[num2str(el_rate*data_offset(i).extra.time/60,'%.1f') ' mL']; 
end

for(i=1:length(data_offset))
    out.handles(i)=plot(data_offset(i).abs_wl,data_offset(i).abs,'linewidth',1);
    text_y=data_offset(i).absf(text_wl)+TEXT_OFFSET;
    out.texthandles(i)=text(text_wl,text_y,data_offset(i).absfile);
end
set(gca,'xlim',xlimits);
set(gca,'ylim',ylimits);
set(gca,'box','on')
% set(gca,'ticklength',[0.015 0.015],'fontsize',12,'color','none');

% draw zero line
% line(xlim,[0 0],'Color','k');

% annotations
% for(i=1:length(data))
%     legendcells(i)={[data(i).absfile]};
%     if(mywl ~=0)
%         for(j=1:length(mywl))
%             legendcells(i)={[char(legendcells(i)) '; ' num2str(mywl(j)) 'nm: ' num2str(data(i).absf(mywl(j)),'%.4f')]};
%         end
%     end
% end
% [legend_h,object_h,plot_h,text_strings]=legend(legendcells,'Interpreter','none');
% 
% % for some resason the first time we call legend, above, it insists on
% % using TeX interpreter so underscores create subscripts. If we call it
% % again it works.
% legend(legendcells,'Interpreter','none','location','Northeast');
% 
% out.legend={legend_h,object_h,plot_h,text_strings};
% out.legendcells=legendcells;

if(nargout>0)
    varargout{1}=out;
end


