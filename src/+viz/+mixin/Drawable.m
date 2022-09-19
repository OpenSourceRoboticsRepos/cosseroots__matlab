classdef Drawable < handle
  %% DRAWABLE
  
  
  
  %% PUBLIC PROPERTIES
  properties ( PartialMatchPriority = 10 )
    
    % Cell array of styling options used during drawing
    Styling (1, :) cell
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Drawable()
      %% DRAWABLE
      
      
      
      % Construct object
      obj@handle();
      
    end
    
  end
  
  
  
  %% PUBLIC DRAWING METHODS
  methods ( Sealed )
    
    function n = nargin(obj)
      %% NARGIN
      
      
      
      % Call implementation
      n = narginImpl(obj);
      
      % If not implemented, return 0 arguments required
      if isempty(n)
        n = 0;
      end
      
    end
    
    
    function h = draw(obj, varargin)
      %% DRAW
      
      
      
      % Require at least one argument
      narginchk(1, Inf);
      
      % Get an axes object
      [cax, args] = axescheck(varargin{:});
      
      % Prepare an axes object if none given
      if isempty(cax) || ishghandle(cax, 'axes')
        cax = newplot(cax);
        pax = cax;
      else
        pax = cax;
        cax = ancestor(cax, 'Axes');
      end
      
      % Validate inputs
      [rargs, kvargs] = validateInputs(obj, args{:});
      
      % Add to current axes
      if ~ishold(cax)
        coHold = onCleanup(@() hold(cax, 'off'));
      end
      hold(cax, 'on');
      
      % Draw the graphics object
      hh = drawImpl(obj, pax, rargs{:});
      
      % Set parent of graphics object to be the axes object
      set(hh, 'Parent', pax);
      
      % Style the graphics object
      sargs = defaultstyle(obj);
      style(obj, hh, sargs{:}, kvargs{:});
      
      % Put axes into foreground
      cax.Visible = 'on';
      set(cax, 'Layer', 'top');
      
      % Enable rotation on axes
      rotate3d(cax);
      
      % H = DRAW(OBJ, ___)
      if nargout > 0
        h = hh;
      end
      
    end
    
    
    function redraw(obj, h, varargin)
      %% REDRAW
      
      
      
      % Require at least one argument
      narginchk(1, Inf);
      
      % Get required number of arguments
      nin = nargin(obj);
      
      % Check we have as much required arguments as we need
      narginchk(2 + nin, Inf);
      
      % Redraw the graphics object
      redrawImpl(obj, h, varargin{:});
      
    end
    
    
    function style(obj, h, varargin)
      %% STYLE
      
      
      
      % Call the underlying style implementation in order to let developers have
      % some freedom over how to process the style arguments
      styleImpl(obj, h, obj.Styling{:}, varargin{:});
      
    end
    
    
    function s = defaultstyle(obj)
      %% DEFAULTSTYLE
      
      
      
      s = defaultstyleImpl(obj);
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
  methods ( Sealed, Access = protected )
    
    function [rargs, kvargs] = validateInputs(obj, varargin)
      %% VALIDATEINPUTS
      
      
      
      % Parse parameters into required and key/value arguments
      [rargs, kvargs] = pvparams(varargin);
      kvargs = matlab.graphics.internal.convertStringToCharArgs(kvargs);
      
      % Validate number of inputs
      validateNumInputs(obj, rargs)
      
    end
    
    
    function validateNumInputs(obj, rargs)
      %% VALIDATENUMINPUTS
      
      
      
      % Get required number of arguments
      nin = nargin(obj);
      
      % Check we have enough input arguments
      if numel(rargs) < nin
        error(message('MATLAB:narginchk:notEnoughInputs'));
      
      % Check we don't have too many input arguments
      elseif numel(rargs) > nin
        error(message('MATLAB:narginchk:tooManyInputs'));
        
      end
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function n = narginImpl(~)
      %% NARGINIMPL
      
      
      
      n = [];
      
    end
    
    
    function styleImpl(~, h, varargin)
      %% STYLEIMPL
      
      
      
      % If any arguments were passed
      if nargin > 2
        set(h, varargin{:});
        
      end
      
    end
    
    
    function s = defaultstyleImpl(obj)
      %% DEFAULTSTYLEIMPL
      
      
      
      s = {};
      
    end
    
    
    function redrawImpl(~, h, varargin)
      %% REDRAWIMPL
      
      
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL DRAWING IMPLEMENTATION METHODS
  methods ( Abstract , Access = protected )
    
    h = drawImpl(obj, cax, varargin)
      %% DRAWIMPL
    
  end
  
end
