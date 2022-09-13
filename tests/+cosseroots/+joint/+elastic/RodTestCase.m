classdef RodTestCase < robotics.joint.elastic.ElasticJointTestCase ...
    & cosseroots.joint.elastic.ElasticJointTestCase
  %% RODTESTCASE
  
  
  
  %% OBJECT PROPERTIES
  properties
    
    rod_
    
    k_
    
    q_
    
  end
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    g = { ...
        tformzero() ...
      , tformrand() ...
    }
    
    q = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
  
    % Gravitational vector
    gv = { zeros(6, 1) , -delta(6, 6) };
    
    % External force axis
    f1ax = { delta(1, 6) , delta(2, 6) , delta(3, 6) };
    
  end
  
  
  
  %% SETUP OF EACH TEST CLASS
  methods ( TestClassSetup )
    
    function makeRod(obj)
      %% MAKEROD
      
      
      
      obj.rod_ = cosseroots.joint.elastic.Poolnoodle();
      
    end
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test , ParameterCombination = 'pairwise' )
    
    function momentLoadScenarios(obj, gv, f1ax)
      %% MOMENTLOADSCENARIOS
      
      
      
      rd_ = obj.rod_;
      
      f1 = rd_.HookeanMatrix * f1ax * pi / rd_.Length;
      
      k = makestate('kinematics', tformzero(), twistzero(), -gv);
      
      qf_ = cosseroots.statics.fsolve(rd_, f1, 1e-6 * ( rand(rd_.NQ, 1) - 0.5 ), k, [], struct('Display', 'off'));
      
      draw(rd_, obj.Axes, 0.0, tformzero(), qf_);
      
    end
    
    
    function drawRod(obj, g, q)
      %% DRAWROD
      
      
      
      draw(obj.rod_, obj.Axes, 0.0, g, q(obj.rod_.NQ, 1));
      
    end
    
  end
  
end
