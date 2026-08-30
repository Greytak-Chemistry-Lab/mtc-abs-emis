function varargout=uvplot_fancy(varargin)
% plot uvvis data versus wavelength or energy with many options
%
% OUT=UVPLOT(DATA,Name,Value)
% plots absorbance curves from qysetup structure vector DATA. 
% Name-Value options:
% mark: vector of 1 or more wl's (in nm) or energies (in eV) to mark and
%      report values in legend
% fig: figure window number, default = gcf
% xlimits: 2-element vector of start and end wavelength (nm) or energy (eV)
%      A default value of xlimits can be specified in uvplot_xlimits preference
% topaxis: 1 = show top axis, 0 = no top axis (default)
% mode: 'eV', 'wl': bottom linear axis in energy (eV,wn) or nm (def.)
% offset: A constant increment by which to vertically offset traces
% colors: A *string* specifying a colormap to use (default='default')
%
% See also: qysetup uvplot uvvis 

% constants
h=6.62607015e-34; % J-s
c=299792458; % m/s
q=1.602176634e-19;
eVnm=1e9*h*c/q;
wnnm=1e7;
myfig=gcf;
colorstring='default';

% default / initialized parameters
xlimits=[200 900]; % nm
if(ispref('greytaklab','uvplot_xlimits'))
    xlimits=getpref('greytaklab','uvplot_xlimits');
end
mywl=[]; % "wavelengths" (or energies) to mark
topaxis=0;
axmode='wl';
axmodes={'wl' 'eV'}; % someday maybe wavenumbers too
offset=0;

option_names={};
option_values={};

if(mod(nargin,2) ~= 1)
    error('Wrong number of input arguments');
else
    data=varargin{1};
    if(nargin>1)
        option_names={ varargin{2:2:end} };
        option_values={ varargin{3:2:end} };
    end
end

% disp(option_names)
% disp(option_values)

for(k=1:length(option_names))
    switch option_names{k}
        case 'mark'
            mywl=option_values{k};
        case 'fig'
            myfig=option_values{k};
        case 'xlimits'
            xlimits=option_values{k};
            notify_abg(sprintf('xlimits=[%f %f]',xlimits(1),xlimits(2)),1);
        case 'colors'
            colorstring=option_values{k};
        case 'topaxis'
            if(option_values{k}~=0)
                topaxis=1;
            end
        case 'mode'
            if(ismember(option_values{k},axmodes))
                axmode=option_values{k}; % Set the axis mode based on user input
                notify_abg(sprintf('Axis mode set to %s', axmode), 1);
            else
                warning('Ignoring unknown axis mode');
            end
        case 'offset'
            offset = option_values{k}; % Set the vertical offset for traces
            notify_abg(sprintf('Vertical offset set to %.3f AU.', offset), 1);
        otherwise
            % warning('Ignoring unknown option %s',option_names{k});
            warning('Ignoring unknown option');
    end
end
% apply vertical offset, if any
data_offset=data; % copy data so we can easily report values in legend
% add an offset to the absorbance values in each spectrum
for(i=1:length(data))
    data_offset(i).abs=data_offset(i).abs+(i-1)*offset;
end
% call qyupdate so that absf function handle will work
qyupdate(data_offset)

% establish appropriate y scale by examining range within limits for each
% spectrum
ylimits(1:2)=0;
switch axmode
    case 'eV'
        xlimits_nm=eVnm./flip(xlimits);
        if(~isempty(mywl))
            mywl_nm=eVnm./flip(mywl);
        end
    case 'wl'
        xlimits_nm=xlimits;
        mywl_nm=mywl;
end
notify_abg(sprintf('xlimits_nm=[%f %f]',xlimits_nm(1),xlimits_nm(2)),0);
for(i=1:length(data))
    ylimits(2)=max([ylimits(2) max(data_offset(i).absf(xlimits_nm(1):xlimits_nm(2)))]);
end
ylimits(1)=ylimits(1)-0.1*(ylimits(2)-ylimits(1));
% disp(ylimits)
ylimits(2)=ylimits(2)+0.1*(ylimits(2)-ylimits(1));


% do it
figure(myfig); % current figure, unless the user has specified
hold all;
ax_bot=gca;
if(strcmp(colorstring,'default')~=1)
    mycolors_f=eval(['@' colorstring]);
    colororder(mycolors_f(length(data)));
    % if(length(data)>5)
    %     colororder(mycolors_f(length(data)));
    % else
    %     colororder(mycolors_f(5));
    % end
else
    colororder('default');
end
switch axmode
    case 'wl'
        for(i=1:length(data))
            out.handles(i)=plot(data(i).abs_wl,data_offset(i).abs,'linewidth',1.0);
            % set(gca,'ColorOrder',mycolors_f(7));
        end
    case 'eV'
        for(i=1:length(data))
            out.handles(i)=plot(ev(data(i).abs_wl),data_offset(i).abs,'linewidth',1.0);
            % set(gca,'ColorOrder',mycolors_f(7));
        end
end
set(ax_bot,'xlim',xlimits);
set(ax_bot,'ylim',ylimits);
set(ax_bot,'Box','off')

% lines
axes(ax_bot); 
line(xlim,[0 0],'Color','k');
if(mywl ~= 0)
    for(i=1:length(mywl))
        line([mywl(i) mywl(i)],ylim,'Color','r');
    end
end

% legend
for(i=1:length(data))
    legendcells(i)={[data(i).absfile]};
    if(mywl ~=0)
        for(j=1:length(mywl))
            switch axmode
                case 'eV'
                    legendcells(i)={[char(legendcells(i)) '; ' ...
                        num2str(mywl(j)) 'eV: ' num2str(data(i).absf(mywl_nm(j)),'%.4f')]};
                case 'wl'
                    legendcells(i)={[char(legendcells(i)) '; ' ...
                        num2str(mywl(j)) 'nm: ' num2str(data(i).absf(mywl_nm(j)),'%.4f')]};                   
            end
        end
    end
end
legend_obj=legend(legendcells,'Interpreter','none');

% axis labels
switch axmode
    case 'eV'
       xlabel('Photon Energy (eV)');
    case 'wl'
       xlabel('Wavelength (nm)');
end
ylabel('Absorbance (AU)')

% for some resason the first time we call legend, above, it insists on
% using TeX interpreter so underscores create subscripts. If we call it
% again it works.
legend_obj=legend(legendcells,'Interpreter','none','location','Northeast');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Add top axis
if(topaxis~=0)
    % it seems you have to set up the second axis after the legend has been
    % created for the first one, or the axis incorrectly appears behind the
    % background color.
    ax_top=axes(); % create new axes
    set(ax_top,'Color','none'); % transparent background
    set(ax_top,'XAxisLocation','top'); 
    set(ax_top,'YLim',[0 1]);
    set(ax_top,'YTick',[]); % get rid of y tick marks, we won't use
    switch axmode
        case 'wl'
            % we are going to have it automatically generate evenly spaced energy
            % values over the range. Matlab will only accept increasing values, so we
            % need to reverse the axis direction for this
            set(ax_top,'XDir','reverse');
            set(ax_top,'XLim',eVnm./flip(xlimits)); % get energy limits
            ax_top_XTickLabel=get(ax_top,'XTickLabel'); % capture automatic tick labels (cell array)
            ax_top_XTick=get(ax_top,'XTick'); % capture automatic tick locations (double array)
            % now switch back to regular direction so we can choose wavelength
            % positions at which these ticks and labels should appear
            set(ax_top,'XDir','normal');
            set(ax_top,'XLim',xlimits);
            ax_top_XTick=eVnm./flip(ax_top_XTick); % convert tick locations to nm
            ax_top_XTickLabel=flip(ax_top_XTickLabel); % re-order tick labels appropriately
            set(ax_top,'XTick',ax_top_XTick); % install ticks
            set(ax_top,'XTickLabel',ax_top_XTickLabel); % install ticks
            % xlabel(ax_top,'Photon Energy (eV)'); 
            % TODO: get more space without messing up overlaid axes
        case 'eV'
            % we are going to have it automatically generate evenly spaced nm
            % values over the range. Matlab will only accept increasing values, so we
            % need to reverse the axis direction for this
            set(ax_top,'XDir','reverse');
            set(ax_top,'XLim',eVnm./flip(xlimits)); % get wavelength limits
            ax_top_XTickLabel=get(ax_top,'XTickLabel'); % capture automatic tick labels (cell array)
            ax_top_XTick=get(ax_top,'XTick'); % capture automatic tick locations (double array)
            % now switch back to regular direction so we can choose wavelength
            % positions at which these ticks and labels should appear
            set(ax_top,'XDir','normal');
            set(ax_top,'XLim',xlimits);
            ax_top_XTick=eVnm./flip(ax_top_XTick); % convert tick locations to nm
            ax_top_XTickLabel=flip(ax_top_XTickLabel); % re-order tick labels appropriately
            set(ax_top,'XTick',ax_top_XTick); % install ticks
            set(ax_top,'XTickLabel',ax_top_XTickLabel); % install ticks
            ax_top.XTickLabelRotation=45; % rotate labels for legibility
            % xlabel(ax_top,'Wavelength (nm)');
            % TODO: get more space without messing up overlaid axes
    end
    % ensures a black line at the top     
    line([1 1]*max(xlim),ylim,'Color','k');
else
    set(ax_bot,'Box','on')
end

out.legend_obj=legend_obj;
out.legendcells=legendcells;
out.ax_bot=ax_bot;
if(topaxis~=0)
    out.ax_top=ax_top;
end

if(nargout>0)
    varargout{1}=out;
end
