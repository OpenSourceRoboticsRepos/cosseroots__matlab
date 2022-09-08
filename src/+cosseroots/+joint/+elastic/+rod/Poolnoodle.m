classdef Poolnoodle < cosseroots.joint.elastic.Rod
  %% POOOLNOODLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Poolnoodle(varargin)
      %% POOLNOODLE
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = cosseroots.model2allowedstrains('inextensible', 'kirchhoff');
      
      % Geometric properties
      Length = 1.60;
      Diameter = 0.07;
      VisualShape = viz.body.Circle('Diameter', Diameter);
      CrossSectionArea = area(VisualShape);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(VisualShape);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Mechanical properties
      YoungsModulus = 0.001 * 1e9;
      ShearModulus  = shearmodulus(YoungsModulus, 1 / 4);
      
      % Inertial properties
      Density = 950;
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
