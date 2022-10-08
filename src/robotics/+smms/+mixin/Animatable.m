classdef ( Abstract ) Animatable < smms.mixin.Drawable
  %% ANIMATABLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Animatable()
      %% ANIMATABLE
      
      
      
      obj@smms.mixin.Drawable();
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function animate(obj, t, varargin)
      %% ANIMATE
      
      
      
      % Require at least one argument
      narginchk(1, Inf);
      
      % Get an axes object
      [cax, args] = axescheck(t, q, varargin{:});
      
      % Prepare an axes object if none given
      if isempty(cax) || ishghandle(cax, 'axes')
        cax = newplot(cax);
        pax = cax;
      else
        pax = cax;
        cax = ancestor(cax, 'Axes');
      end
      
      % Pop time vector off of all arguments
      t = args{1};
      args(1) = [];
      
      % Validate inputs
      [rargs, kvargs] = validateInputs(obj, args{:});
      
      % Get options for animation
      [opts, kvargs] = parseOptions(obj, kvargs);
      
      % Prepare required arguments to be suitable for animation
      rargs = deal(prepareArguments(obj, rargs{:}));
      
      % Add to current axes
      if ~ishold(cax)
        coHold = onCleanup(@() hold(cax, 'off'));
      end
      hold(cax, 'on');
      
      % Draw the graphics object
      hh = draw(obj, pax, rargs{:,1});
      
      % Set parent of graphics object to be the axes object
      set(hh, 'Parent', pax);
      
      % Style the graphics object
      sargs = defaultstyle(obj);
      style(obj, hh, sargs{:}, kvargs{:});
      
      % Initialize loop variables
      isdone = false;
      it = 1;
      nt = numel(t);
      
      % Initialize axes title
      thstr = [ '%.3fs / ' , sprintf('%.3fs', t(end)) ];
      fhTitle = @(t) sprintf(thstr, t);
      cax.Title.Interpreter = 'latex';
      cax.Title.String = fhTitle(t(it));
      
      % Put axes into foreground
      cax.Visible = 'on';
      set(cax, 'Layer', 'top');
      
      % Enable rotation on axes
      rotate3d(cax);
      
      % Run start function
      opts.StartFcn(cax, t(it));
      
      % Loop for animation
      while ~isdone && isvalid(cax)
        % Redraw everything
        redraw(obj, hh, rargs{:,it});
        
        % Update axes title
        cax.Title.String = fhTitle(t(it));
        
        % Update drawing
        drawnow('limitrate');
      
        % Run update function
        opts.UpdateFcn(cax, t(it));
        
        % Advance counter
        it = it + 1;
        % And check if we are done animating
        isdone = it > nt;
        
      end
      
      % Run stop function
      opts.StopFcn(cax, t(end));
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function rargs = prepareArguments(obj, varargin)
      %% PREPAREARGUMENTS
      
      
      
      args = cell(1, nargin(obj));
      
      [args{1:end}] = prepareArgumentsImpl(obj, varargin{:});
      
      rargs = cat(2, args{:});
      
    end
    
    
    function [opts, kvargs] = parseOptions(obj, kvargs)
      %% PARSEOPTIONS
      
      
      
      animopts = struct( ...
          'StartFcn'  , @noop ...
        , 'StopFcn'   , @noop ...
        , 'UpdateFcn' , @noop ...
      );
      
      kvargs_ = cell2struct(kvargs(2:2:end), kvargs(1:2:end), 2);
      
      opts   = animopts * kvargs_;
      kvargs_ = kvargs_ - opts;
      
      kvargs = transpose([ fieldnames(kvargs_) , struct2cell(kvargs_) ]);
      kvargs = transpose(cat(1, kvargs(:)));
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function varargout = prepareArgumentsImpl(obj, varargin)
      %% PREPAREARGUMENTSIMPL
      
      
      
      % Loop over every argument and turn it into a cell array splitting it
      % along its last dimension
      nargs = nargin - 1;
      varargout = cell(1, nargs);
      for iarg = 1:nargs
        varargout{iarg} = num2cell(varargin{iarg}, 1);
        
      end
      
    end
    
  end
  
end
