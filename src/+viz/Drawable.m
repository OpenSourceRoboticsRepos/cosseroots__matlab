classdef Drawable < handle
  %% DRAWABLE
  
  
  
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
    
    
    function h = setup(obj, varargin)
      %% SETUP
      
      
      
      % Set up the graphics object
      h = setupImpl(obj, varargin{:});
      
    end
    
    
    function h = draw(obj, varargin)
      %% DRAW
      
      
      
      % Require at least one argument
      narginchk(1, Inf);
      
      % Get an axes object
      [cax, args] = axescheck(varargin{:});
      
      % Prepare an axes object if none given
      if isempty(cax)
        cax = newplot(cax);
      end
      
      % Validate inputs
      [rargs, kvargs] = validateInputs(obj, args{:});
      
      % Setup the graphics object
      hh = setup(obj, rargs{:});
      
      % Style the graphics object
      sargs = defaultstyle(obj);
      style(obj, hh, sargs{:}, kvargs{:});
      
      % Set parent to axes object
      set(hh, 'Parent', cax);
      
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
      
      
      
      % Simply apply the styles
      styleImpl(obj, h, varargin{:});
      
    end
    
    
    function s = defaultstyle(obj)
      %% DEFAULTSTYLE
      
      
      
      s = defaultstyleImpl(obj);
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function f = faces(obj, varargin)
      %% FACES
      
      
      
      f = facesImpl(obj, varargin{:});
      
    end
    
    
    function v = vertices(obj, varargin)
      %% VERTICES
      
      
      
      v = verticesImpl(obj, varargin{:});
      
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
    
    
    function h = setupImpl(obj, varargin)
      %% SETUPIMPL
      
      
      
      % Create a patch object
      h = patch( ...
          'Faces'   , faces(obj, varargin{:}) ...
        , 'Vertices', vertices(obj, varargin{:}) ...
      );
      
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
    
    
    function redrawImpl(obj, h, varargin)
      %% REDRAWIMPL
      
      
      
      % If the drawable object requires some arguments to its drawing function,
      % then we assume its display to be variable thus we need to redraw it
      if nargin(obj) > 0
        set( ...
            h ...
          , 'Vertices', vertices(obj, varargin{:}) ...
        );
        
      end
      
    end
    
  end
  
  
  
  %% INTERNAL ABSTRACT DRAWING METHODS
  methods ( Abstract , Access = protected )
    
    f = facesImpl(obj, varargin)
      %% FACESIMPL
    
    v = verticesImpl(obj, varargin)
      %% VERTICESIMPL
    
  end
  
end
