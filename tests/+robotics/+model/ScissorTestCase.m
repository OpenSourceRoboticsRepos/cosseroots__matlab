classdef ScissorTestCase < robotics.model.ModelTestCase
  %% SCISSORTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawModelAtInitialState(obj)
      %% DRAWMODELATINITIALSTATE
      
      
      
      m = robotics.model.Scissor();
      t = 0.0;
      q = q0(m);
      
      draw(m, t, q);
      
    end
    
    
    function drawModelAtRandomState(obj)
      %% DRAWMODELATRANDOMSTATE
      
      
      
      m = robotics.model.Scissor();
      t = 0.0;
      q = randQ(m);
      
      draw(m, t, q);
      
    end
    
    
    function redrawModelAtRandomState(obj)
      %% REDRAWMODELATRANDOMSTATE
      
      
      
      m = robotics.model.Scissor();
      t = 0.0;
      q = q0(m);
      
      h = draw(m, t, q);
      
      tn = 0.0;
      qn = randQ(m);
      
      redraw(m, h, tn, qn);
      
    end
    
  end
  
end
