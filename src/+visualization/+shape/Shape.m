classdef Shape < handle ...
    & matlab.mixin.Drawable ...
    & matlab.mixin.SetGet
  %% SHAPE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Scaling factor used in visualization
    Scale (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Shape()
      %% SHAPE
      
      
      
      obj@handle();
      obj@matlab.mixin.Drawable();
      obj@matlab.mixin.SetGet();
      
      set( ...
          obj ...
        , 'FaceColor', color('LightGray') ...
      );
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed )
    
    function v = vertices(obj)
      %% VERTICES
      
      
      
      v = verticesImpl(obj);
      
    end
    
    
    function f = faces(obj)
      %% FACES
      
      
      
      f = facesImpl(obj);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Abstract , Access = protected )
    
    v = verticesImpl(obj)
      %% VERTICESIMPL
    
    
    f = facesImpl(obj)
      %% FACESIMPL
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function canvasImpl(obj, p, R, varargin)
      %% CANVASIMPL
      
      
      
      % Create canvas
      obj.Canvas = patch( ...
          obj.Axes ...
        , 'Faces'     , faces(obj) ...
        , 'Vertices'  , vertices(obj) ...
        , 'FaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth' , 1.5 ...
        , varargin{:} ...
      );
      
    end
    
    
    function drawImpl(obj, p, R, varargin)
      %% DRAWIMPL
      
      
            
      % Update canvas
      set( ...
          obj.Canvas ...
        , 'Vertices', vertices(obj) * transpose(R) + transpose(p) ...
      );
      
    end
    
  end
  
end

