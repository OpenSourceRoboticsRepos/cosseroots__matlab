classdef NPendulumTestCase < robotics.model.ModelTestCase
  %% NPENDULUMTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawModelAtInitialState(obj)
      %% DRAWMODELATINITIALSTATE
      
      
      
      m = robotics.model.NPendulum(4);
      t = 0.0;
      q = m.Q0;
      
      draw(m, t, q);
      
    end
    
    
    function drawModelAtRandomState(obj)
      %% DRAWMODELATINITIALSTATE
      
      
      
      m = robotics.model.NPendulum(4);
      t = 0.0;
      q = randQ(m);
      
      draw(m, t, q);
      
    end
    
  end
  
end
