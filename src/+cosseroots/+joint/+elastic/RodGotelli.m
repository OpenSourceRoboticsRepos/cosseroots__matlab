classdef RodGotelli < cosseroots.joint.elastic.Rod
  %% RODGOTELLI
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RodGotelli(varargin)
      %% RODGOTELLI
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = [ 0 , 1 , 0 , 0 , 0 , 0 ];
      
      % Geometric properties
      Length = 1.00;
      Radius = 0.001;
      VisualShape = viz.body.Circle('Radius', Radius);
      CrossSectionArea = area(VisualShape);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(VisualShape);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Mechanical properties
      YoungsModulus = 21 * 1e4 * 1e6;
      ShearModulus  =  1       * 1e6;
      
      % Inertial properties
      Density = 7800;
      HookeanMatrix = blkdiag( ...
          diag([ ShearModulus  , YoungsModulus , YoungsModulus ]) .* MomentOfArea ...
        , diag([ YoungsModulus , ShearModulus  , ShearModulus  ]) .* CrossSectionArea ...
      );
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj@cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
        , 'DampingMatrix'        , DampingMatrix ...
        , 'VisualShape'          , VisualShape ...
        , 'HookeanMatrix'        , HookeanMatrix ...
        , 'Length'               , Length ...
        , 'ShapeFunction'        , ShapeFunction ...
        , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
        , varargin{:} ...
      );
      
    end
    
  end
  
end
