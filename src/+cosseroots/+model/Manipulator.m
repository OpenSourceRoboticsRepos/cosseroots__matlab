classdef Manipulator < cosseroots.model.Model
  %% MANIPULATOR
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Manipulator(varargin)
      %% MANIPULATOR
      
      
      
      % Definition of bodies
      bodies = { ...
        ... % Body index: 1
          robotics.body.Cuboid(0, 0.1, 0.1, 0.1) ...
      };

      % Definition of joints
      joints = { ...
        ... % Joint index: 1
          cosseroots.joint.elastic.rod.Poolnoodle() ...
      };

      % Definition of kinematic tree
      ktr = ktbranch( ...
          'Parent'  , 0 ...
        , 'Children', [] ...
      );
      
      % Make object
      obj@cosseroots.model.Model( ...
          varargin{:} ...
        , 'Body'        , bodies ...
        , 'Joint'       , joints ...
        , 'Tree'        , ktr ...
      );
      
    end
    
  end
  
end
