classdef PointMass < viz.shape.Shape ...
    & viz.shape.Faceted ...
    & viz.shape.Spatial ...
    & geometry.PointMass
  %% CYLINDRICALTUBE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PointMass(varargin)
      %% POINTMASS
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      obj@viz.shape.Faceted();
      obj@viz.shape.Spatial();
      obj@geometry.PointMass();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      
      end
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1;
    
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      v = zeros(1, 3);
    
    end
    
    
    function s = defaultstyleImpl(obj)
      %% DEFAULTSTYLEIMPL
      
      
      s = [ ...
        defaultstyleImpl@viz.shape.Shape(obj) ...
        , { ...
           'Marker'          , 'o' ...
          , 'MarkerSize'      , 12 ...
          , 'MarkerFaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
          , 'MarkerEdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
        } ...
      ];
      
    end
    
  end
  
end
