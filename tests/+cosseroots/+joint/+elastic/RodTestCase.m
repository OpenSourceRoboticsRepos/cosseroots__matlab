classdef RodTestCase < robotics.joint.elastic.ElasticJointTestCase
  %% RODTESTCASE
  
  
  
  methods ( Test )
    
    function drawUndeformedJointAtTformunit(obj)
      %% DRAWUNDEFORMEDJOINTATTFORMUNIT
      
      
      
      rod = cosseroots.joint.elastic.Rod();
      
      t = 0.0;
      g = tformunit();
      q = zeros(rod.NQ, 1);
      
      draw(rod, t, g, q);
      
      view(3);
      
    end
    
    
    function redrawUndeformedJointAtTformunit(obj)
      %% REDRAWUNDEFORMEDJOINTATTFORMUNIT
      
      
      
      rod = cosseroots.joint.elastic.Rod();
      
      t = 0.0;
      g = tformunit();
      q = zeros(rod.NQ, 1);
      
      h = draw(rod, t, g, q);
      
      gn = tformunit();
      qn = randbnd([ -pi , +pi ], [ rod.NQ , 1]);
      
      redraw(rod, h, t, gn, qn);
      
      view(3);
      
    end
    
    
    function drawDeformedJointAtTformunit(obj)
      %% DRAWDEFORMEDJOINTATTFORMUNIT
      
      
      
      rod = cosseroots.joint.elastic.Rod();
      
      t = 0.0;
      g = tformrand();
      q = zeros(rod.NQ, 1);
      
      draw(rod, t, g, q);
      
      view(3);
      
    end
    
    
    function redrawDeformedJointAtTformunit(obj)
      %% REDRAWDEFORMEDJOINTATTFORMUNIT
      
      
      
      rod = cosseroots.joint.elastic.Rod();
      
      t = 0.0;
      g = tformunit();
      q = zeros(rod.NQ, 1);
      
      h = draw(rod, t, g, q);
      
      gn = tformrand();
      qn = randbnd([ -pi , +pi ], [ rod.NQ , 1]);
      
      redraw(rod, h, t, gn, qn);
      
      view(3);
      
    end
    
  end
  
end
