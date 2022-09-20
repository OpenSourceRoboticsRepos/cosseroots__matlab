classdef NPendulumTestCase < robotics.model.ModelTestCase
  %% NPENDULUMTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawModelAtInitialState(obj)
      %% DRAWMODELATINITIALSTATE
      
      
      
      
      
      m = robotics.model.NPendulum(4);
      t = 0.0;
      q = initialState(mdl);
      
      draw(m, t, q);
      
    end
    
    
    function drawModelAtRandomState(obj)
      %% DRAWMODELATINITIALSTATE
      
      
      
      m = robotics.model.NPendulum(4);
      t = 0.0;
      q = randomState(m);
      
      draw(m, t, q);
      
    end
    
    
    function redrawModelAtRandomState(obj)
      %% REDRAWMODELATRANDOMSTATE
      
      
      
      m = robotics.model.NPendulum(4);
      t = 0.0;
      q = initialState(m);
      
      h = draw(m, t, q);
      
      tn = 0.0;
      qn = randomState(m);
      
      draw(m, t, q);
      
    end
    
  end
  
end
