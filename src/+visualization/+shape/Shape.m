classdef Shape < handle ...
    & matlab.mixin.SetGet ...
    & matlab.mixin.Drawable
  %% SHAPE
  
  
  
  %% PUBLIC TRANSIENT PROPERTIES
  properties ( Transient )
    
    Parent
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Shape()
      %% SHAPE
      
      
      
      obj@handle();
      obj@matlab.mixin.SetGet();
      obj@matlab.mixin.Drawable();
      
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed )
    
    function v = vertices(obj, varargin)
      %% VERTICES
      
      
      
      v = verticesImpl(obj, varargin{:});
      
    end
    
    
    function f = faces(obj, varargin)
      %% FACES
      
      
      
      f = facesImpl(obj, varargin{:});
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL IMPLEMENTATION METHODS
  methods ( Abstract , Access = protected )
    
    v = verticesImpl(obj, varargin)
      %% VERTICESIMPL
    
    
    f = facesImpl(obj, varargin)
      %% FACESIMPL
    
  end
  
  
  
  %% INTERNAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function s = defaultstyleImpl(obj)
      %% DEFAULTSTYLEIMPL
      
      
      
      s = {};
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function s = defaultstyle(obj)
      %% DEFAULTSTYLE
      
      
      
      % Get default styles
      s = defaultstyleImpl(obj);
      
      % If provided as a structure, convert to a cell array
      if isstruct(s)
        s = struct2varargin(s);
      end
      
    end
    
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Create canvas
      obj.Canvas = patch( ...
          ax ...
        , 'Faces'     , faces(obj, varargin{:}) ...
        , 'Vertices'  , vertices(obj, varargin{:}) ...
        , 'FaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth' , 1.5 ...
      );
      
      % Get default style for the shape
      s = defaultstyle(obj);
      
      % Set if there are any
      if numel(s) > 0
        set(obj.Canvas, s{:});
        
      end
      
    end
    
    
    function drawImpl(obj, varargin)
      %% DRAWIMPL
      
      
      
    end
    
  end
  
end

