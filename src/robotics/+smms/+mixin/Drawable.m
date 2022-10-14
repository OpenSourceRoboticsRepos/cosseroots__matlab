classdef ( Abstract ) Drawable < smms.internal.Base
  %% DRAWABLE
  
  
  
  %% PUBLIC PROPERTIES
  properties ( Dependent )
    
    % Cell array of styling options used during drawing
    Styling (1, 1) struct
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.Base} )
    
    % Represent styling as a cell array
    StylingCell (1, :) cell = cell(1, 0)
    
  end
  
  
  
  %% PUBLIC DRAWING METHODS
  methods ( Sealed )
    
    function n = drawNargin(obj)
      %% DRAWNARGIN
      
      
      
      % Call implementation
      n = drawNarginImpl(obj);
      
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
      [rargs, kvargs] = drawValidateInputs(obj, args{:});
      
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
      sargs = defaultStyle(obj);
      style(obj, hh, sargs{:}, obj.StylingCell{:}, kvargs{:});
      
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
      nin = drawNargin(obj);
      
      % Check we have as much required arguments as we need
      narginchk(2 + nin, Inf);
      
      % Redraw the graphics object
      redrawImpl(obj, h, varargin{:});
      
    end
    
    
    function style(obj, h, varargin)
      %% STYLE
      
      
      
      % Call the underlying style implementation in order to let developers have
      % some freedom over how to process the style arguments
      if nargin > 2
        drawStyleImpl(obj, h, varargin{:});
      end
      
    end
    
    
    function s = defaultStyle(obj)
      %% DEFAULTSTYLE
      
      
      
      s = drawDefaultStyleImpl(obj);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Styling(obj)
      %% GET.STYLING
      
      
      
      v = struct(obj.StylingCell{:});
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Styling(obj, v)
      %% SET.STYLING
      
      
      
      obj.StylingCell = transpose(cat(2, fieldnames(v), struct2cell(v)));
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
  methods ( Sealed, Access = protected )
    
    function [rargs, kvargs] = drawValidateInputs(obj, varargin)
      %% DRAWVALIDATEINPUTS
      
      
      
      % Parse parameters into required and key/value arguments
      [rargs, kvargs] = pvparams(varargin);
      kvargs = matlab.graphics.internal.convertStringToCharArgs(kvargs);
      
      % Validate number of inputs
      drawValidateNumInputs(obj, rargs)
      
    end
    
    
    function drawValidateNumInputs(obj, rargs)
      %% DRAWVALIDATENUMINPUTS
      
      
      
      % Get required number of arguments
      nin = drawNargin(obj);
      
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
    
    function n = drawNarginImpl(~)
      %% DRAWNARGINIMPL
      
      
      
      n = [];
      
    end
    
    
    function drawStyleImpl(~, h, varargin)
      %% DRAWSTYLEIMPL
      
      
      
      set(h, varargin{:});
      
    end
    
    
    function s = drawDefaultStyleImpl(~)
      %% DRAWDEFAULTSTYLEIMPL
      
      
      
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
