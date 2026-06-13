<?xml version="1.0"?>
<!DOCTYPE xsl:stylesheet [
  <!ENTITY nl "&#xA;">
]>

<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0" encoding="ISO-8859-1">

  <xsl:output method="xml" doctype-system="http://cpntools.org/DTD/6/cpn.dtd" doctype-public="-//CPN//DTD CPNXML 1.0//EN"/>

  <xsl:template match="Program">

    <xsl:comment>
      Creating a Petri Net
    </xsl:comment>
    <workspaceElements>
      <xsl:text>&nl;</xsl:text>

      <generator tool="CPN Tools" version="4.0.1" format="6"/>
      <xsl:text>&nl;</xsl:text>

      <cpnet>
        <xsl:text>&nl;</xsl:text>

        <xsl:call-template name="globbox"/>

        <xsl:call-template name="page"/>

        <!--<xsl:call-template name="instances"/>-->

        <xsl:call-template name="options"/>

        <!--<xsl:call-template name="binders"/>-->

        <xsl:call-template name="monitorblock"/>

        <xsl:call-template name="IndexNode"/>

        <xsl:call-template name="fusion"/>

      </cpnet>
      <xsl:text>&nl;</xsl:text>
    </workspaceElements>
    <xsl:text>&nl;</xsl:text>
  </xsl:template>

  <xsl:template name="page">

    <xsl:for-each select="descendant::AsynchOp/List/ReacInstance">
      <page id="{Opt/IdUse/@name}">
        <xsl:text>&nl;</xsl:text>
        <pageattr name="{Opt/IdUse/@name}"/>
        <xsl:text>&nl;</xsl:text>

        <xsl:call-template name="ClockDomain"/>

      </page>
      <xsl:text>&nl;</xsl:text>
    </xsl:for-each>

    <page id="scheduler">
      <xsl:text>&nl;</xsl:text>
      <pageattr name="scheduler"/>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Scheduler"/>

    </page>
    <xsl:text>&nl;</xsl:text>

  </xsl:template>

  <xsl:template name="Scheduler">

    <xsl:comment>
      ====================== Creating a cyclic scheduler by default======================
    </xsl:comment>
    <xsl:text>&nl;</xsl:text>

    <xsl:for-each select="descendant::AsynchOp/List/ReacInstance">

      <place id="{@id}sp0">
        <posattr x="100" y="{500-200*position()}"/>
        <lineattr colour="Black" thick="1" type="Solid"/>
        <textattr colour="Black" bold="false"/>
        <text><xsl:value-of select="Opt/IdUse/@name"/>_start</text>
        <type id="{@id}sp0a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
        <xsl:if test="position()=1">
            <initmark id="{@id}sp0b">
                <text tool="CPN Tools" version="4.0.1">1`()</text>
            </initmark>
        </xsl:if>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}sp1">
        <posattr x="500" y="{500-200*position()}"/>
        <lineattr colour="Black" thick="1" type="Solid"/>
        <textattr colour="Black" bold="false"/>
        <text><xsl:value-of select="Opt/IdUse/@name"/>_finish</text>
        <type id="{@id}sp1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}st1" explicit="false">
        <posattr x="300" y="{500-200*position()}"/>
        <lineattr colour="Black" thick="1" type="solid"/>
        <textattr colour="Black" bold="false"/>
        <text><xsl:value-of select="Opt/IdUse/@name"/>_subpage</text>
        <!--<subst subpage="{Opt/IdUse/@name}" portsock="({@id}p0,{@id}sp0)({@id}p1,{@id}sp1)">-->
        <subst subpage="{Opt/IdUse/@name}">
          <subpageinfo id="{@id}spg" name="{Opt/IdUse/@name}">
            <posattr x="281.5" y="{486-500*position()}"/>
            <fillattr colour="White" pattern="Solid" filled="false"/>
            <lineattr colour="Black" thick="0" type="Solid"/>
            <textattr colour="Black" bold="false"/>
          </subpageinfo>
        </subst>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}st2" explicit="false">
        <posattr x="300" y="{400-200*position()}"/>
        <lineattr colour="Black" thick="1" type="solid"/>
        <textattr colour="Black" bold="false"/>
        <text><xsl:value-of select="Opt/IdUse/@name"/>_next</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}sa1" orientation="PtoT" order="1">
        <lineattr colour="Black" thick="1" type="Solid"/>
        <transend idref="{@id}st1"/>
        <placeend idref="{@id}sp0"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}sa2" orientation="TtoP" order="1">
        <lineattr colour="Black" thick="1" type="Solid"/>
        <transend idref="{@id}st1"/>
        <placeend idref="{@id}sp1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}sa3" orientation="PtoT" order="1">
        <lineattr colour="Black" thick="1" type="Solid"/>
        <transend idref="{@id}st2"/>
        <placeend idref="{@id}sp1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:choose>
        <xsl:when test="position()=last()">
          <arc id="{@id}sa4" orientation="TtoP" order="1">
            <lineattr colour="Black" thick="1" type="Solid"/>
            <transend idref="{@id}st2"/>
            <placeend idref="{../*[1]/@id}sp0"/>
          </arc>
        </xsl:when>
        <xsl:otherwise>
          <arc id="{@id}sa4" orientation="TtoP" order="1">
            <lineattr colour="Black" thick="1" type="Solid"/>
            <transend idref="{@id}st2"/>
            <placeend idref="{following-sibling::*[1]/@id}sp0"/>
          </arc>
        </xsl:otherwise>
      </xsl:choose>

    </xsl:for-each>

  </xsl:template>


  <xsl:template name="fusion">
    <xsl:for-each select="descendant::AsynchOp/List/ReacInstance/ReactionDecl/List/ParameterJ[IdUse/@name='output_chan']">

        <fusion id="{IdDecl/@name}f1"
                name="{IdDecl/@name}req">
            <fusion_elm idref="{IdDecl/@name}reqr"/>
            <fusion_elm idref="{IdDecl/@name}reqs"/>
        </fusion><xsl:text>&nl;</xsl:text>

        <fusion id="{IdDecl/@name}f2"
                name="{IdDecl/@name}ack">
            <fusion_elm idref="{IdDecl/@name}ackr"/>
            <fusion_elm idref="{IdDecl/@name}acks"/>
        </fusion><xsl:text>&nl;</xsl:text>

        <fusion id="{IdDecl/@name}f3"
                name="{IdDecl/@name}rp">
            <fusion_elm idref="{IdDecl/@name}rpr"/>
            <fusion_elm idref="{IdDecl/@name}rps"/>
        </fusion><xsl:text>&nl;</xsl:text>

        <fusion id="{IdDecl/@name}f4"
                name="{IdDecl/@name}sp">
            <fusion_elm idref="{IdDecl/@name}spr"/>
            <fusion_elm idref="{IdDecl/@name}sps"/>
        </fusion><xsl:text>&nl;</xsl:text>
    </xsl:for-each>

  </xsl:template>

  <xsl:template name="ClockDomain">

    <xsl:comment>
      ====================== Creating a synchronizer and initiating the control flow ======================
    </xsl:comment>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p0">
      <posattr x="600" y="600"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text><xsl:value-of select="Opt/IdUse/@name"/>_start</text>
      <type id="{@id}p0a">
        <text tool="CPN Tools" version="4.0.1">UNIT</text>
      </type>
      <port id="{@id}p0p" type="In">
        <posattr x="580" y="580"/>
        <fillattr colour="White" pattern="Solid" filled="false"/>
        <lineattr colour="Blue" thick="0" type="Solid"/>
        <textattr colour="Blue" bold="false"/>
      </port>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p1">
      <posattr x="400" y="900"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text><xsl:value-of select="Opt/IdUse/@name"/>_finish</text>
      <type id="{@id}p1a">
        <text tool="CPN Tools" version="4.0.1">UNIT</text>
      </type>
      <port id="{@id}p1p" type="Out">
        <posattr x="380" y="880"/>
        <fillattr colour="White" pattern="Solid" filled="false"/>
        <lineattr colour="Blue" thick="0" type="Solid"/>
        <textattr colour="Blue" bold="false"/>
      </port>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p2">
      <posattr x="300" y="500"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>request_p</text>
      <type id="{@id}p2a">
        <text tool="CPN Tools" version="4.0.1">UNIT</text>
      </type>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p3">
      <posattr x="400" y="500"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>request_r</text>
      <type id="{@id}p3a">
        <text tool="CPN Tools" version="4.0.1">INT</text>
      </type>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p4">
      <posattr x="500" y="500"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>ticks</text>
      <type id="{@id}p4a">
        <text tool="CPN Tools" version="4.0.1">UNIT</text>
      </type>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p5">
      <posattr x="300" y="700"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>pauses</text>
      <type id="{@id}p5a">
        <text tool="CPN Tools" version="4.0.1">INT</text>
      </type>
      <initmark id="{@id}p5b">
        <text tool="CPN Tools" version="4.0.1">1`0</text>
      </initmark>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p6">
      <posattr x="400" y="700"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>reactions</text>
      <type id="{@id}p6a">
        <text tool="CPN Tools" version="4.0.1">INT</text>
      </type>
      <initmark id="{@id}p6b">
        <text tool="CPN Tools" version="4.0.1">1`1</text>
      </initmark>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p7">
      <posattr x="500" y="700"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>hold</text>
      <type id="{@id}p7a">
        <text tool="CPN Tools" version="4.0.1">INT</text>
      </type>
      <initmark id="{@id}p7b">
        <text tool="CPN Tools" version="4.0.1">1`1</text>
      </initmark>
    </place>
    <xsl:text>&nl;</xsl:text>

    <place id="{@id}p8">
      <posattr x="100" y="0"/>
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>zygote</text>
      <type id="{@id}p8a">
        <text tool="CPN Tools" version="4.0.1">UNIT</text>
      </type>
      <initmark id="{@id}p8b">
        <text tool="CPN Tools" version="4.0.1">1`()</text>
      </initmark>
    </place>
    <xsl:text>&nl;</xsl:text>

    <trans id="{@id}t1" explicit="false">
      <posattr x="200" y="0"/>
      <lineattr colour="Blue" thick="1" type="solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>async_fork</text>
      <priority id="{@id}t1d">
        <posattr x="180" y="-20"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">P_90</text>
      </priority>
    </trans>
    <xsl:text>&nl;</xsl:text>

    <trans id="{@id}t2" explicit="false">
      <posattr x="500" y="600"/>
      <lineattr colour="Blue" thick="1" type="solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>resume</text>
      <priority id="{@id}t2d">
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">P_1001</text>
      </priority>
    </trans>
    <xsl:text>&nl;</xsl:text>

    <trans id="{@id}t3" explicit="false">
      <posattr x="300" y="600"/>
      <lineattr colour="Blue" thick="1" type="solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>modify_p</text>
      <priority id="{@id}t3d">
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">P_1001</text>
      </priority>
    </trans>
    <xsl:text>&nl;</xsl:text>

    <trans id="{@id}t4" explicit="false">
      <posattr x="400" y="600"/>
      <lineattr colour="Blue" thick="1" type="solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>modify_r</text>
      <priority id="{@id}t4d">
        <posattr x="380" y="580"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">P_90</text>
      </priority>
    </trans>
    <xsl:text>&nl;</xsl:text>

    <trans id="{@id}t5" explicit="false">
      <posattr x="400" y="800"/>
      <lineattr colour="Blue" thick="1" type="solid"/>
      <textattr colour="Blue" bold="false"/>
      <text>sync</text>
      <priority id="{@id}t5d">
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">P_1001</text>
      </priority>
      <cond id="{@id}t5a">
        <posattr x="380" y="1320"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">[p=r, r &gt; 0]</text>
      </cond>
    </trans>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a1" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t1"/>
      <placeend idref="{@id}p4"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a3" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t3"/>
      <placeend idref="{@id}p2"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a4" orientation="TtoP" order="2">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t3"/>
      <placeend idref="{@id}p5"/>
      <annot id="{@id}a4a">
        <posattr x="320" y="650"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">p+1</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a5" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t3"/>
      <placeend idref="{@id}p5"/>
      <annot id="{@id}a5a">
        <posattr x="280" y="650"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">p</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a6" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p5"/>
      <annot id="{@id}a6a">
        <posattr x="370" y="750"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">p</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a7" orientation="TtoP" order="2">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p5"/>
      <annot id="{@id}a7a">
        <posattr x="330" y="750"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">0</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a8" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t4"/>
      <placeend idref="{@id}p3"/>
      <annot id="{@id}a8a">
        <posattr x="400" y="550"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">n</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a9" orientation="TtoP" order="2">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t4"/>
      <placeend idref="{@id}p6"/>
      <annot id="{@id}a9a">
        <posattr x="410" y="630"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">if n = 0 then r - 1 else r + n</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a10" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t4"/>
      <placeend idref="{@id}p6"/>
      <annot id="{@id}a10a">
        <posattr x="390" y="650"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a11" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p6"/>
      <annot id="{@id}a11a">
        <posattr x="410" y="750"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a12" orientation="TtoP" order="2">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p6"/>
      <annot id="{@id}a12a">
        <posattr x="390" y="750"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a13" orientation="TtoP" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p1"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a14" orientation="TtoP" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t5"/>
      <placeend idref="{@id}p7"/>
      <annot id="{@id}a14a">
        <posattr x="450" y="750"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a15" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t2"/>
      <placeend idref="{@id}p7"/>
      <annot id="{@id}a15a">
        <posattr x="500" y="650"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a16" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t2"/>
      <placeend idref="{@id}p0"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a17" orientation="TtoP" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t2"/>
      <placeend idref="{@id}p4"/>
      <annot id="{@id}a17a">
        <posattr x="500" y="550"/>
        <textattr colour="Blue" bold="false"/>
        <text tool="CPN Tools" version="4.0.1">r`()</text>
      </annot>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a18" orientation="PtoT" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t1"/>
      <placeend idref="{@id}p8"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <arc id="{@id}a0" orientation="TtoP" order="1">
      <lineattr colour="Blue" thick="1" type="Solid"/>
      <transend idref="{@id}t1"/>
      <placeend idref="{ReactionDecl/List/InstanceInitializer/Block/List/*[1]/@id}p1"/>
    </arc>
    <xsl:text>&nl;</xsl:text>

    <xsl:call-template name="SignalDeclStmt">
      <xsl:with-param name="colour">Fucia</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="EmitStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Navy</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="PauseStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Red</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="AbortStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Black</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="SuspendStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Yellow</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="TrapStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Aqua</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="ExitStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Purple</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="WhileStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Lime</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="ParallelOp">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Green</xsl:with-param>
    </xsl:call-template>-->

    <xsl:call-template name="PresentStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Olive</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="SendStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Navy</xsl:with-param>
    </xsl:call-template>

    <xsl:call-template name="ReceiveStmt">
      <xsl:with-param name="synchronizerid"><xsl:value-of select="@id"/></xsl:with-param>
      <xsl:with-param name="colour">Purple</xsl:with-param>
    </xsl:call-template>

  </xsl:template>


  <xsl:template name="SendStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="ReactionDecl/List/ParameterJ[IdUse/@name='output_chan']">

      <xsl:comment>
        ====================== Creating sockets for send ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}vals">
        <posattr x="-1100" y="{350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_val_s</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}reqs">
        <posattr x="-1000" y="{350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_req_s</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p2f" name="{IdDecl/@name}req">
            <posattr x="-1000" y="{350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}acks">
        <posattr x="-900" y="{350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_ack_s</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p3f" name="{IdDecl/@name}ack">
            <posattr x="-900" y="{350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}rps">
        <posattr x="-800" y="{350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_rp_s</text>
        <type id="{@id}p4a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p4f" name="{IdDecl/@name}rp">
            <posattr x="-800" y="{350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}sps">
        <posattr x="-700" y="{350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_sp_s</text>
        <type id="{@id}p5a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p5f" name="{IdDecl/@name}sp">
            <posattr x="-700" y="{350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

    </xsl:for-each>

    <xsl:for-each select="descendant::SendStmt">

      <xsl:comment>
        ====================== Creating a send ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p1">
        <posattr x="-600" y="{400*position()-300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p0">
        <posattr x="-400" y="{400*position()-300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p0</text>
        <type id="{@id}p0a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="-100" y="{400*position()-400}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="-200" y="{400*position()-300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p6">
        <posattr x="-100" y="{400*position()-100}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p6</text>
        <type id="{@id}p6a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="-500" y="{400*position()-300}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1012</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="-300" y="{400*position()-300}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1012</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="-300" y="{400*position()-400}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t3</text>
        <cond id="{@id}t3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=2]</text>
        </cond>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_501</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t4" explicit="false">
        <posattr x="-100" y="{400*position()-400}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t4</text>
        <priority id="{@id}t4d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1012</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t5" explicit="false">
        <posattr x="-400" y="{400*position()-200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t5</text>
        <cond id="{@id}t5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=1 orelse p=4]</text>
        </cond>
        <priority id="{@id}t5d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_501</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t6" explicit="false">
        <posattr x="-300" y="{400*position()-200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t6</text>
        <cond id="{@id}t6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=1]</text>
        </cond>
        <priority id="{@id}t6d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1012</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t7" explicit="false">
        <posattr x="-200" y="{400*position()-200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t7</text>
        <cond id="{@id}t7a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=4]</text>
        </cond>
        <priority id="{@id}t7d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_92</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t8" explicit="false">
        <posattr x="-100" y="{400*position()-200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t8d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_10001</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t8</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{IdDecl/@name}sps"/>
        <annot id="{@id}a2a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a4a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">4</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a7" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{$synchronizerid}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a8" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a8a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a9" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{IdDecl/@name}vals"/>
        <annot id="{@id}a9a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a10" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{IdDecl/@name}reqs"/>
        <annot id="{@id}a10a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a11" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}reqs"/>
        <annot id="{@id}a11a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a12" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a12a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a13" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{$synchronizerid}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a14" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a14a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a15" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t8"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a15a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a16" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}sps"/>
        <annot id="{@id}a16a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a17" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a17a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a18" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}acks"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a19" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{IdDecl/@name}acks"/>
        <annot id="{@id}a18a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a20" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a20a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a21" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{IdDecl/@name}rps"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a22" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a22a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a23" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t8"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a23a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if p=4 then 4 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a24" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a25" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a25a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">2</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a26" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a26a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">3</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="nestingChannel">

        <xsl:with-param name="synchronizerid"><xsl:value-of select="$synchronizerid"/></xsl:with-param>
        <xsl:with-param name="id"><xsl:value-of select="@id"/></xsl:with-param>
        <xsl:with-param name="name"><xsl:value-of select="IdDecl/@name"/></xsl:with-param>
        <xsl:with-param name="position"><xsl:value-of select="position()"/></xsl:with-param>
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

      </xsl:call-template>

      <xsl:if test="preceding-sibling::*[1]">
        <trans id="{@id}t0" explicit="false">
          <posattr x="-600" y="{400*position()-400}"/>
          <lineattr colour="{$colour}" thick="1" type="solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>t0</text>
          <priority id="{@id}t0d">
            <textattr colour="Blue" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">P_1012</text>
          </priority>
        </trans>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a0" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{preceding-sibling::*[1]/@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a00" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>


  <xsl:template name="ReceiveStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="ReactionDecl/List/ParameterJ[IdUse/@name='input_chan']">

      <xsl:comment>
        ====================== Creating sockets for receive ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}varr">
        <posattr x="-1100" y="{-350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_var_r</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}ackr">
        <posattr x="-1000" y="{-350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_ack_r</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p2f" name="{IdDecl/@name}ack">
            <posattr x="-1000" y="{-350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}reqr">
        <posattr x="-900" y="{-350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_req_r</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p3f" name="{IdDecl/@name}req">
            <posattr x="-900" y="{-350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}spr">
        <posattr x="-800" y="{-350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_sp_r</text>
        <type id="{@id}p4a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p4f" name="{IdDecl/@name}sp">
            <posattr x="-800" y="{-350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}rpr">
        <posattr x="-700" y="{-350*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/>_rp_r</text>
        <type id="{@id}p5a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <fusioninfo id="{@id}p5f" name="{IdDecl/@name}rp">
            <posattr x="-700" y="{-350*position()}"/>
        </fusioninfo>
      </place>
      <xsl:text>&nl;</xsl:text>

    </xsl:for-each>

    <xsl:for-each select="descendant::ReceiveStmt">

      <xsl:comment>
        ====================== Creating a receive ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p1">
        <posattr x="-600" y="{-400*position()+300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p0">
        <posattr x="-400" y="{-400*position()+300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p0</text>
        <type id="{@id}p0a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="-100" y="{-400*position()+400}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="-200" y="{-400*position()+300}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p6">
        <posattr x="-100" y="{-400*position()+100}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p6</text>
        <type id="{@id}p6a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="-500" y="{-400*position()+300}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1013</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="-300" y="{-400*position()+300}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1013</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="-300" y="{-400*position()+400}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t3</text>
        <cond id="{@id}t3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=2]</text>
        </cond>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_502</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t4" explicit="false">
        <posattr x="-100" y="{-400*position()+400}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t4</text>
        <priority id="{@id}t4d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1013</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t5" explicit="false">
        <posattr x="-400" y="{-400*position()+200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t5d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_502</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t5</text>
        <cond id="{@id}t5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=1 orelse p=4]</text>
        </cond>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t6" explicit="false">
        <posattr x="-300" y="{-400*position()+200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t6</text>
        <cond id="{@id}t6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=1]</text>
        </cond>
        <priority id="{@id}t6d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1013</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t7" explicit="false">
        <posattr x="-200" y="{-400*position()+200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t7</text>
        <cond id="{@id}t7a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[p=4]</text>
        </cond>
        <priority id="{@id}t7d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1013</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t8" explicit="false">
        <posattr x="-100" y="{-400*position()+200}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t8d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_10002</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t8</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{IdDecl/@name}rpr"/>
        <annot id="{@id}a2a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a4a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">4</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a7" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{$synchronizerid}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a8" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a8a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a9" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{IdDecl/@name}ackr"/>
        <annot id="{@id}a9a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a10" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}ackr"/>
        <annot id="{@id}a10a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a11" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}varr"/>
        <annot id="{@id}a11a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">n</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a12" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a12a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a13" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{$synchronizerid}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a14" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a14a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a15" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t8"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a15a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a16" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}rpr"/>
        <annot id="{@id}a16a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1`1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a17" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a17a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a18" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{IdDecl/@name}reqr"/>
        <annot id="{@id}a18a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">n</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a19" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{IdDecl/@name}reqr"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a20" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a20a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a21" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{IdDecl/@name}spr"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a22" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{@id}p6"/>
        <annot id="{@id}a22a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">p</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a23" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t8"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a23a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if p=4 then 4 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a24" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t7"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a25" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t6"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a25a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">2</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a26" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t5"/>
        <placeend idref="{@id}p0"/>
        <annot id="{@id}a26a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">3</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="preceding-sibling::*[1]">
        <trans id="{@id}t0" explicit="false">
          <posattr x="-600" y="{400*position()-400}"/>
          <lineattr colour="{$colour}" thick="1" type="solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>t0</text>
          <priority id="{@id}t0d">
            <textattr colour="Blue" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">P_1013</text>
          </priority>
        </trans>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a0" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{preceding-sibling::*[1]/@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a00" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="SignalDeclStmt">

    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::SignalDeclStmt">

      <xsl:comment>
        ====================== Creating a signal declaration ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{IdDecl/@name}">
        <posattr x="{900+100*position()}" y="500"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="IdDecl/@name"/></text>
        <type id="{IdDecl/@name}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p1">
        <posattr x="500" y="{100-100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="700" y="{100-100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="600" y="{100-100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1002</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="preceding-sibling::*[1]">
        <trans id="{@id}t0" explicit="false">
          <posattr x="400" y="{100-100*position()}"/>
          <lineattr colour="{$colour}" thick="1" type="solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>t0</text>
          <priority id="{@id}t0d">
            <textattr colour="Blue" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">P_1002</text>
          </priority>
        </trans>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a0" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{preceding-sibling::*[1]/@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a00" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="PauseStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::PauseStmt">

      <xsl:comment>
        ====================== Creating a pause ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="900" y="{500+100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="2000" y="{500+100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="900" y="{500+100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="950" y="{500+100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1004</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="1050" y="{500+100*position()}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_HIGH</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t2</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{$synchronizerid}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p3"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p3"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{$synchronizerid}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="nesting">

        <xsl:with-param name="synchronizerid"><xsl:value-of select="$synchronizerid"/></xsl:with-param>

        <xsl:with-param name="id"><xsl:value-of select="@id"/></xsl:with-param>

        <xsl:with-param name="position"><xsl:value-of select="position()"/></xsl:with-param>

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

      <xsl:if test="((preceding-sibling::*[1])and(not(preceding-sibling::*[1][self::TypeAccess])))">
        <trans id="{@id}t0" explicit="false">
          <posattr x="850" y="{500+100*position()}"/>
          <lineattr colour="{$colour}" thick="1" type="solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>t0</text>
          <priority id="{@id}t0d">
            <textattr colour="Blue" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">P_1004</text>
          </priority>
        </trans>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a0" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{preceding-sibling::*[1]/@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a00" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t0"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="nesting">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="id"/>
    <xsl:param name="position"/>
    <xsl:param name="colour"/>

    <xsl:choose>

      <xsl:when test="(ancestor::AbortStmt)or(ancestor::SuspendStmt)or(ancestor::TrapStmt)">

        <xsl:for-each select="ancestor::AbortStmt|ancestor::TrapStmt|ancestor::SuspendStmt">

          <xsl:call-template name="preemption">
            <xsl:with-param name="synchronizerid"><xsl:value-of select="$synchronizerid"/></xsl:with-param>
            <xsl:with-param name="position"><xsl:value-of select="position()"/></xsl:with-param>
            <xsl:with-param name="pauseId"><xsl:value-of select="$id"/></xsl:with-param>
            <xsl:with-param name="pausePosition"><xsl:value-of select="$position"/></xsl:with-param>
            <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:when>

      <xsl:otherwise>
        <arc id="{@id}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t2"/>
          <placeend idref="{@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="preemption">

    <xsl:param name="synchronizerid"/>
    <xsl:param name="position"/>
    <xsl:param name="pauseId"/>
    <xsl:param name="pausePosition"/>
    <xsl:param name="colour"/>

    <xsl:if test="local-name()='AbortStmt'">
      <place id="{$pauseId}p{$position+3}">
        <posattr x="{1050+100*$position}" y="{500+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'p',$position+3)"/></text>
        <type id="{$pauseId}p{$position+3}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+2}" explicit="false">
        <posattr x="{1100+100*$position}" y="{520+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+2}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_503</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+2)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+3}" explicit="false">
        <posattr x="{1100+100*$position}" y="{480+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+3}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_503</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+3)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        ====================== Creating a pause in abort ======================
      </xsl:comment>
      <arc id="{$pauseId}a{$position*8}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+1}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+2}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+3}" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <xsl:choose>
          <xsl:when test="LogNotExpr">
            <placeend idref="{LogNotExpr/TypeAccess/IdUse/@name}"/>
          </xsl:when>
          <xsl:otherwise>
            <placeend idref="{TypeAccess/IdUse/@name}"/>
          </xsl:otherwise>
        </xsl:choose>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+4}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <xsl:choose>
          <xsl:when test="LogNotExpr">
            <placeend idref="{LogNotExpr/TypeAccess/IdUse/@name}"/>
          </xsl:when>
          <xsl:otherwise>
            <placeend idref="{TypeAccess/IdUse/@name}"/>
          </xsl:otherwise>
        </xsl:choose>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+5}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$pauseId}a{$position*8+5}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+6}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$pauseId}a{$position*8+6}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if k = 0 then 1 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+7}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{$pauseId}a{$position*8+7}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="position()=last()">
        <arc id="{$pauseId}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$pauseId}t{$position*2+2}"/>
          <placeend idref="{$pauseId}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>
    </xsl:if>

    <xsl:if test="local-name()='TrapStmt'">
      <place id="{$pauseId}p{$position+3}">
        <posattr x="{1050+100*$position}" y="{500+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'p',$position+3)"/></text>
        <type id="{$pauseId}p{$position+3}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+2}" explicit="false">
        <posattr x="{1100+100*$position}" y="{520+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+2}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_503</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+2)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+3}" explicit="false">
        <posattr x="{1100+100*$position}" y="{480+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+3}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_503</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+3)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+1}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+2}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+3}" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+4}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+5}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$pauseId}a{$position*8+5}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+6}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$pauseId}a{$position*8+6}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if k = 0 then 1 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+7}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{$pauseId}a{$position*8+7}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="position()=last()">
        <arc id="{$pauseId}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$pauseId}t{$position*2+2}"/>
          <placeend idref="{$pauseId}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>
    </xsl:if>

    <xsl:if test="local-name()='SuspendStmt'">
      <place id="{$pauseId}p{$position+3}">
        <posattr x="{1050+100*$position}" y="{500+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'p',$position+3)"/></text>
        <type id="{$pauseId}p{$position+3}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+2}" explicit="false">
        <posattr x="{1100+100*$position}" y="{520+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+2)"/></text>
        <priority id="{$pauseId}t{$position*2+2}d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1014</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+3}" explicit="false">
        <posattr x="{1100+100*$position}" y="{480+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+3)"/></text>
        <priority id="{$pauseId}t{$position*2+3}d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1014</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+1}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+2}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+3}" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+4}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+5}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="position()=last()">
        <arc id="{$pauseId}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$pauseId}t{$position*2+2}"/>
          <placeend idref="{$pauseId}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>
    </xsl:if>
  </xsl:template>

  <xsl:template name="nestingChannel">

    <xsl:param name="synchronizerid"/>
    <xsl:param name="id"/>
    <xsl:param name="name"/>
    <xsl:param name="position"/>
    <xsl:param name="colour"/>

    <xsl:if test="local-name()='SendStmt'">
    <xsl:if test="(ancestor::AbortStmt)or(ancestor::SuspendStmt)or(ancestor::TrapStmt)">
      <xsl:for-each select="ancestor::AbortStmt|ancestor::TrapStmt|ancestor::SuspendStmt">
        <xsl:call-template name="preemptionChannel">
          <xsl:with-param name="synchronizerid"><xsl:value-of select="$synchronizerid"/></xsl:with-param>
          <xsl:with-param name="position"><xsl:value-of select="position()"/></xsl:with-param>
          <xsl:with-param name="channelId"><xsl:value-of select="$id"/></xsl:with-param>
          <xsl:with-param name="channelName"><xsl:value-of select="$name"/></xsl:with-param>
          <xsl:with-param name="channelPosition"><xsl:value-of select="$position"/></xsl:with-param>
          <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
          <xsl:with-param name="direction"><xsl:value-of select="1"/></xsl:with-param>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:if>
    </xsl:if>

    <xsl:if test="local-name()='ReceiveStmt'">
    <xsl:if test="(ancestor::AbortStmt)or(ancestor::SuspendStmt)or(ancestor::TrapStmt)">
      <xsl:for-each select="ancestor::AbortStmt|ancestor::TrapStmt|ancestor::SuspendStmt">
        <xsl:call-template name="preemptionChannel">
          <xsl:with-param name="synchronizerid"><xsl:value-of select="$synchronizerid"/></xsl:with-param>
          <xsl:with-param name="position"><xsl:value-of select="position()"/></xsl:with-param>
          <xsl:with-param name="channelId"><xsl:value-of select="$id"/></xsl:with-param>
          <xsl:with-param name="channelName"><xsl:value-of select="$name"/></xsl:with-param>
          <xsl:with-param name="channelPosition"><xsl:value-of select="$position"/></xsl:with-param>
          <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
          <xsl:with-param name="direction"><xsl:value-of select="-1"/></xsl:with-param>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:if>
  </xsl:if>

  </xsl:template>

  <xsl:template name="preemptionChannel">

    <xsl:param name="synchronizerid"/>
    <xsl:param name="position"/>
    <xsl:param name="channelId"/>
    <xsl:param name="channelName"/>
    <xsl:param name="channelPosition"/>
    <xsl:param name="colour"/>
    <xsl:param name="direction"/>

    <xsl:if test="local-name()='AbortStmt'">
      <xsl:comment>
        ====================== Creating a Channel Preemption ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$channelId}t{$position+10}" explicit="false">
        <posattr x="{400+100*$position}" y="{200*$channelPosition*$direction}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$channelId}t{$position+10}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_<xsl:value-of select="100+$position"/></text>
        </priority>
        <text><xsl:value-of select="concat('id',$channelId,'t',$position+10)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$channelId}a{$position*10+20}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$channelId}t{$position+10}"/>
        <placeend idref="{$channelId}p6"/>
        <annot id="{$channelId}a{$position*10}a+20">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="$direction='1'">
        <arc id="{$channelId}a{$position*10+21}" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$channelId}t{$position+10}"/>
          <placeend idref="{$channelName}sps"/>
          <annot id="{$channelId}a{$position*10+21}a">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">k</text>
          </annot>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{$channelId}a{$position*10+26}" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{$channelId}t{$position+10}"/>
            <placeend idref="{$channelName}reqs"/>
            <annot id="{$channelId}a{$position*10+26}a">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">k</text>
            </annot>
        </arc>
        <xsl:text>&nl;</xsl:text>

      </xsl:if>

      <xsl:if test="$direction='-1'">
        <arc id="{$channelId}a{$position*10+21}" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$channelId}t{$position+10}"/>
          <placeend idref="{$channelName}rpr"/>
          <annot id="{$channelId}a{$position*10+21}a">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">k</text>
          </annot>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{$channelId}a{$position*10+26}" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{$channelId}t{$position+10}"/>
            <placeend idref="{$channelName}reqr"/>
            <annot id="{$channelId}a{$position*10+26}a">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">k</text>
            </annot>
        </arc>
        <xsl:text>&nl;</xsl:text>

      </xsl:if>

      <arc id="{$channelId}a{$position*10+22}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$channelId}t{$position+10}"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$channelId}a{$position*10+23}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$channelId}t{$position+10}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$channelId}a{$position*10+23}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$channelId}a{$position*10+24}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$channelId}t{$position+10}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$channelId}a{$position*10+24}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if k = 0 then 1 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$channelId}a{$position*10+25}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$channelId}t{$position+10}"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{$channelId}a{$position*10+25}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>
    </xsl:if>

    <xsl:if test="local-name()='TrapStmt'">
      <place id="{$pauseId}p{$position+3}">
        <posattr x="{1050+100*$position}" y="{500+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'p',$position+3)"/></text>
        <type id="{$pauseId}p{$position+3}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+2}" explicit="false">
        <posattr x="{1100+100*$position}" y="{520+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+2}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_504</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+2)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+3}" explicit="false">
        <posattr x="{1100+100*$position}" y="{480+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{$pauseId}t{$position*2+3}d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_504</text>
        </priority>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+3)"/></text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+1}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+2}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+3}" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+4}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+5}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a9a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+6}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{@id}p3"/>
        <annot id="{$pauseId}a{$position*8+6}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if k = 0 then 1 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+7}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{$pauseId}a{$position*8+7}a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="position()=last()">
        <arc id="{$pauseId}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$pauseId}t{$position*2+2}"/>
          <placeend idref="{$pauseId}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>
    </xsl:if>

    <xsl:if test="local-name()='SuspendStmt'">
      <place id="{$pauseId}p{$position+3}">
        <posattr x="{1050+100*$position}" y="{500+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'p',$position+3)"/></text>
        <type id="{$pauseId}p{$position+3}a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+2}" explicit="false">
        <posattr x="{1100+100*$position}" y="{520+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+2)"/></text>
        <priority id="{$pauseId}t{$position*2+2}d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1015</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{$pauseId}t{$position*2+3}" explicit="false">
        <posattr x="{1100+100*$position}" y="{480+100*$pausePosition}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text><xsl:value-of select="concat('id',$pauseId,'t',$position*2+3)"/></text>
        <priority id="{$pauseId}t{$position*2+3}d">
          <textattr colour="Blue" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1015</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+1}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+2}" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p{$position+3}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+3}" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+2}"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+4}" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{$pauseId}a{$position*8+5}" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{$pauseId}t{$position*2+3}"/>
        <placeend idref="{$pauseId}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:if test="position()=last()">
        <arc id="{$pauseId}a6" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{$pauseId}t{$position*2+2}"/>
          <placeend idref="{$pauseId}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>
        <xsl:text>&nl;</xsl:text>
      </xsl:if>
    </xsl:if>
  </xsl:template>

  <xsl:template name="EmitStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::EmitStmt">

      <xsl:comment>
        ====================== Creating a signal emission ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p1">
        <posattr x="{900+350*position()}" y="400"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1000+350*position()}" y="400"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="{950+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p4">
        <posattr x="{1050+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p4</text>
        <type id="{@id}p4a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p5">
        <posattr x="{1150+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p5</text>
        <type id="{@id}p5a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+350*position()}" y="400"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1003</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1000+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_91</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t2</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="{1100+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t3</text>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1003</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t4" explicit="false">
        <posattr x="{1200+350*position()}" y="350"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <priority id="{@id}t4d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_91</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t4</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p3"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p3"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{$synchronizerid}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a7" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{IdDecl/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a8" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a9" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{$synchronizerid}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a10" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p5"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a11" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p5"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a12" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{$synchronizerid}p4"/>

      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a13" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{IdDecl/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">400</xsl:with-param>

        <xsl:with-param name="w">350</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="ParallelOp">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::ParallelOp">

      <xsl:comment>
        ====================== Creating parallel blocks ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p1">
        <posattr x="{900+300*position()}" y="300"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1150+300*position()}" y="300"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+300*position()}" y="300"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1010</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1100+300*position()}" y="300"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1010</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{@id}a2a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1"><xsl:value-of select="count(List/ParallelBlock)-1"/></text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{@id}a3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below are the Blocks
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <xsl:for-each select="List/ParallelBlock/Block">
        <place id="{@id}p1">
          <posattr x="{1050+300*position()}" y="{350-50*position()}"/>
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>p1</text>
          <type id="{@id}p1a">
            <text tool="CPN Tools" version="4.0.1">UNIT</text>
          </type>
        </place>
        <xsl:text>&nl;</xsl:text>

        <trans id="{@id}t1" explicit="false">
          <posattr x="{1000+300*position()}" y="{350-50*position()}"/>
          <lineattr colour="{$colour}" thick="1" type="solid"/>
          <textattr colour="{$colour}" bold="false"/>
          <text>id<xsl:value-of select="@id"/>t1</text>
          <priority id="{@id}t1d">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">P_1010</text>
          </priority>
        </trans>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a1" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{../../../@id}t1"/>
          <placeend idref="{List/*[1]/@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a2" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t1"/>
          <placeend idref="{List/*[position()=last()-1]/@id}p2"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a3" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t1"/>
          <placeend idref="{$synchronizerid}p3"/>
          <annot id="{@id}a3a">
            <textattr colour="{$colour}" bold="false"/>
            <text tool="CPN Tools" version="4.0.1">0</text>
          </annot>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a4" orientation="TtoP" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{@id}t1"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

        <arc id="{@id}a5" orientation="PtoT" order="1">
          <lineattr colour="{$colour}" thick="1" type="Solid"/>
          <transend idref="{../../../@id}t2"/>
          <placeend idref="{@id}p1"/>
        </arc>
        <xsl:text>&nl;</xsl:text>

      </xsl:for-each>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">300</xsl:with-param>

        <xsl:with-param name="w">300</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="WhileStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::WhileStmt">

      <xsl:comment>
        ====================== Creating a loop ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+250*position()}" y="150"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1050+250*position()}" y="150"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+250*position()}" y="150"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1009</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1000+250*position()}" y="150"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1009</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below is the Block
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>

      <xsl:choose>

        <xsl:when test="Block/*">
          <arc id="{Block/@id}a1" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t1"/>
            <placeend idref="{Block/List/*[1]/@id}p1"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{@id}a2" orientation="PtoT" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{Block/List/*[position()=last()]/@id}p2"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{@id}a3" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{Block/List/*[1]/@id}p1"/>
          </arc>
          <xsl:text>&nl;</xsl:text>
        </xsl:when>

        <xsl:otherwise>
          <arc id="{*[2]/@id}a0" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t1"/>
            <placeend idref="{*[2]/@id}p1"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{@id}a2" orientation="PtoT" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{*[position()=last()]/@id}p2"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{@id}a3" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{*[2]/@id}p1"/>
          </arc>
          <xsl:text>&nl;</xsl:text>
        </xsl:otherwise>
      </xsl:choose>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">150</xsl:with-param>

        <xsl:with-param name="w">250</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="PresentStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::PresentStmt">

      <xsl:comment>
        ====================== Creating a conditional test =====================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+300*position()}" y="-250"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1050+300*position()}" y="-250"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+300*position()}" y="-250"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1011</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{950+300*position()}" y="-300"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1011</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="{1000+300*position()}" y="-250"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t3</text>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1011</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t4" explicit="false">
        <posattr x="{1000+300*position()}" y="-300"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t4</text>
        <priority id="{@id}t4d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1011</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="BOTHDIR" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="Inhibitor" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{TypeAccess/IdUse/@name}"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t4"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below is the Block
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <arc id="{Block/@id}a1" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{Block/List/*[1]/@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{Block/@id}a3" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{Block/List/*[last()]/@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:choose>

        <xsl:when test="Opt/Block/*">
          <arc id="{Block/@id}a2" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{Opt/Block/List/*[1]/@id}p1"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{Block/@id}a4" orientation="PtoT" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t4"/>
            <placeend idref="{Opt/Block/List/*[last()]/@id}p2"/>
          </arc>
          <xsl:text>&nl;</xsl:text>
        </xsl:when>

        <xsl:otherwise>
          <place id="{@id}p0">
            <posattr x="{975+300*position()}" y="-300"/>
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <textattr colour="{$colour}" bold="false"/>
            <text>id<xsl:value-of select="@id"/>p0</text>
            <type id="{@id}p0a">
              <text tool="CPN Tools" version="4.0.1">UNIT</text>
            </type>
          </place>
          <xsl:text>&nl;</xsl:text>

          <arc id="{Block/@id}a2" orientation="TtoP" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t2"/>
            <placeend idref="{@id}p0"/>
          </arc>
          <xsl:text>&nl;</xsl:text>

          <arc id="{Block/@id}a4" orientation="PtoT" order="1">
            <lineattr colour="{$colour}" thick="1" type="Solid"/>
            <transend idref="{@id}t4"/>
            <placeend idref="{@id}p0"/>
          </arc>
          <xsl:text>&nl;</xsl:text>
        </xsl:otherwise>
      </xsl:choose>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">-250</xsl:with-param>

        <xsl:with-param name="w">300</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="AbortStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::AbortStmt">

      <xsl:comment>
        ====================== Creating a preemption watchdog ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+250*position()}" y="50"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1100+250*position()}" y="50"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="{1000+250*position()}" y="0"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <initmark id="{@id}p3b">
          <text tool="CPN Tools" version="4.0.1">1`0</text>
        </initmark>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+250*position()}" y="50"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1016</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1050+250*position()}" y="50"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1016</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="{1050+250*position()}" y="0"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <cond id="{@id}t3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[k=1]</text>
        </cond>
        <text>id<xsl:value-of select="@id"/>t3</text>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1016</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{@id}a4a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below is the Block
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <arc id="{Block/@id}a1" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{Block/List/*[1]/@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{Block/@id}a2" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{Block/List/*[last()]/@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">50</xsl:with-param>

        <xsl:with-param name="w">250</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="SuspendStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::SuspendStmt">

      <xsl:comment>
        ====================== Creating a halt watchdog ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+250*position()}" y="-50"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1100+250*position()}" y="-50"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+250*position()}" y="-50"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1006</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1050+250*position()}" y="-50"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1006</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below is the Block
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <arc id="{Block/@id}a1" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{Block/List/*[1]/@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{Block/@id}a2" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{Block/List/*[last()]/@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">-50</xsl:with-param>

        <xsl:with-param name="w">250</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="TrapStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::TrapStmt">

      <xsl:comment>
        ====================== Creating a trap ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+250*position()}" y="-100"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1100+250*position()}" y="-100"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p3">
        <posattr x="{1000+250*position()}" y="-130"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p3</text>
        <type id="{@id}p3a">
          <text tool="CPN Tools" version="4.0.1">INT</text>
        </type>
        <initmark id="{@id}p3b">
          <text tool="CPN Tools" version="4.0.1">1`0</text>
        </initmark>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p4">
        <posattr x="{1000+250*position()}" y="-170"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p4</text>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+250*position()}" y="-100"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1007</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t2" explicit="false">
        <posattr x="{1050+250*position()}" y="-100"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t2</text>
        <priority id="{@id}t2d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1007</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t3" explicit="false">
        <posattr x="{1050+250*position()}" y="-150"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <cond id="{@id}t3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">[k=1]</text>
        </cond>
        <priority id="{@id}t3d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_LOW</text>
        </priority>
        <text>id<xsl:value-of select="@id"/>t3</text>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{@id}a4a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a6" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p3"/>
        <annot id="{@id}a6a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a7" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t3"/>
        <placeend idref="{@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:comment>
        Below is the Block
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <arc id="{Block/@id}a1" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{Block/List/*[1]/@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{Block/@id}a2" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t2"/>
        <placeend idref="{Block/List/*[last()]/@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">-100</xsl:with-param>

        <xsl:with-param name="w">250</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="ExitStmt">
    <xsl:param name="synchronizerid"/>
    <xsl:param name="colour"/>

    <xsl:for-each select="descendant::TrapStmt/List/ExitStmt">

      <xsl:comment>
        ====================== Creating an exit ======================
      </xsl:comment>
      <xsl:text>&nl;</xsl:text>
      <place id="{@id}p1">
        <posattr x="{900+200*position()}" y="-200"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p1</text>
        <type id="{@id}p1a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <place id="{@id}p2">
        <posattr x="{1000+200*position()}" y="-200"/>
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>p2</text>
        <type id="{@id}p2a">
          <text tool="CPN Tools" version="4.0.1">UNIT</text>
        </type>
      </place>
      <xsl:text>&nl;</xsl:text>

      <trans id="{@id}t1" explicit="false">
        <posattr x="{950+200*position()}" y="-200"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t1</text>
        <priority id="{@id}t1d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1008</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a1" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a2" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{parent::List/parent::TrapStmt/@id}p4"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a3" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{$synchronizerid}p3"/>
        <annot id="{@id}a3a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">0</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a4" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{parent::List/parent::TrapStmt/@id}p3"/>
        <annot id="{@id}a4a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">k</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a5" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t1"/>
        <placeend idref="{parent::List/parent::TrapStmt/@id}p3"/>
        <annot id="{@id}a5a">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">if k = 0 then 1 else 1</text>
        </annot>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <xsl:call-template name="Connect">

        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>

        <xsl:with-param name="x">850</xsl:with-param>

        <xsl:with-param name="y">-200</xsl:with-param>

        <xsl:with-param name="w">200</xsl:with-param>
      </xsl:call-template>

      <xsl:call-template name="ConnectExit">
        <xsl:with-param name="colour"><xsl:value-of select="$colour"/></xsl:with-param>
      </xsl:call-template>

    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Connect">

    <xsl:param name="colour"/>

    <xsl:param name="x"/>

    <xsl:param name="y"/>

    <xsl:param name="w"/>


    <xsl:if test="preceding-sibling::*[1]">
      <trans id="{@id}t0" explicit="false">
        <posattr x="{$x+$w*position()}" y="{$y}"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="@id"/>t0</text>
        <priority id="{@id}t0d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1016</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a0" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t0"/>
        <placeend idref="{preceding-sibling::*[1]/@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{@id}a00" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{@id}t0"/>
        <placeend idref="{@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>
    </xsl:if>

  </xsl:template>

  <xsl:template name="ConnectExit">

    <xsl:param name="colour"/>

    <xsl:if test="following-sibling::*[1][self::ExitStmt]"><xxx/>
      <trans id="{following-sibling::ExitStmt[1]/@id}t0" explicit="false">
        <posattr x="1000" y="-150"/>
        <lineattr colour="{$colour}" thick="1" type="solid"/>
        <textattr colour="{$colour}" bold="false"/>
        <text>id<xsl:value-of select="following-sibling::ExitStmt[1]/@id"/>t0</text>
        <priority id="{following-sibling::ExitStmt[1]/@id}t0d">
          <textattr colour="{$colour}" bold="false"/>
          <text tool="CPN Tools" version="4.0.1">P_1017</text>
        </priority>
      </trans>
      <xsl:text>&nl;</xsl:text>

      <arc id="{following-sibling::ExitStmt[1]/@id}a0" orientation="PtoT" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{following-sibling::ExitStmt[1]/@id}t0"/>
        <placeend idref="{@id}p2"/>
      </arc>
      <xsl:text>&nl;</xsl:text>

      <arc id="{following-sibling::ExitStmt[1]/@id}a00" orientation="TtoP" order="1">
        <lineattr colour="{$colour}" thick="1" type="Solid"/>
        <transend idref="{following-sibling::ExitStmt[1]/@id}t0"/>
        <placeend idref="{following-sibling::ExitStmt[1]/@id}p1"/>
      </arc>
      <xsl:text>&nl;</xsl:text>
    </xsl:if>
  </xsl:template>

  <xsl:template name="globbox">
    <globbox>
      <xsl:text>&nl;</xsl:text>
      <block id="ID1412310166">
        <id>Standard priorities</id>
        <ml id="idp90">val P_90 = 90;
          <layout>val P_90 = 90;</layout>
        </ml>
        <ml id="idp91">val P_91 = 91;
          <layout>val P_91 = 91;</layout>
        </ml>
        <ml id="idp92">val P_92 = 92;
          <layout>val P_92 = 92;</layout>
        </ml>
        <ml id="idp93">val P_93 = 93;
          <layout>val P_93 = 93;</layout>
        </ml>
        <ml id="idptop">val P_TOP = 100;
          <layout>val P_TOP = 100;</layout>
        </ml>
        <ml id="idp101">val P_101 = 101;
          <layout>val P_101 = 101;</layout>
        </ml>
        <ml id="idp102">val P_102 = 102;
          <layout>val P_102 = 102;</layout>
        </ml>
        <ml id="idp103">val P_103 = 103;
          <layout>val P_103 = 103;</layout>
        </ml>
        <ml id="idp104">val P_104 = 104;
          <layout>val P_104 = 104;</layout>
        </ml>
        <ml id="idp105">val P_105 = 105;
          <layout>val P_105 = 105;</layout>
        </ml>
        <ml id="idp106">val P_106 = 106;
          <layout>val P_106 = 106;</layout>
        </ml>
        <ml id="idp107">val P_107 = 107;
          <layout>val P_107 = 107;</layout>
        </ml>
        <ml id="idp108">val P_108 = 108;
          <layout>val P_108 = 108;</layout>
        </ml>
        <ml id="idp109">val P_109 = 109;
          <layout>val P_109 = 109;</layout>
        </ml>
        <ml id="idp110">val P_110 = 110;
          <layout>val P_110 = 110;</layout>
        </ml>
        <ml id="idp111">val P_111 = 111;
          <layout>val P_111 = 111;</layout>
        </ml>
        <ml id="idphigh">val P_HIGH = 500;
          <layout>val P_HIGH = 500;</layout>
        </ml>
        <ml id="idp501">val P_501 = 501;
          <layout>val P_501 = 501;</layout>
        </ml>
        <ml id="idp502">val P_502 = 502;
          <layout>val P_502 = 502;</layout>
        </ml>
        <ml id="idp503">val P_503 = 503;
          <layout>val P_503 = 503;</layout>
        </ml>
        <ml id="idpnormal">val P_NORMAL = 1000;
          <layout>val P_NORMAL = 1000;</layout>
        </ml>
        <ml id="idp1001">val P_1001 = 1001;
          <layout>val P_1001 = 1001;</layout>
        </ml>
        <ml id="idp1002">val P_1002 = 1002;
          <layout>val P_1002 = 1002;</layout>
        </ml>
        <ml id="idp1003">val P_1003 = 1003;
          <layout>val P_1003 = 1003;</layout>
        </ml>
        <ml id="idp1004">val P_1004 = 1004;
          <layout>val P_1004 = 1004;</layout>
        </ml>
        <ml id="idp1005">val P_1005 = 1005;
          <layout>val P_1005 = 1005;</layout>
        </ml>
        <ml id="idp1006">val P_1006 = 1006;
          <layout>val P_1006 = 1006;</layout>
        </ml>
        <ml id="idp1007">val P_1007 = 1007;
          <layout>val P_1007 = 1007;</layout>
        </ml>
        <ml id="idp1008">val P_1008 = 1008;
          <layout>val P_1008 = 1008;</layout>
        </ml>
        <ml id="idp1009">val P_1009 = 1009;
          <layout>val P_1009 = 1009;</layout>
        </ml>
        <ml id="idp1010">val P_1010 = 1010;
          <layout>val P_1010 = 1010;</layout>
        </ml>
        <ml id="idp1011">val P_1011 = 1011;
          <layout>val P_1011 = 1011;</layout>
        </ml>
        <ml id="idp1012">val P_1012 = 1012;
          <layout>val P_1012 = 1012;</layout>
        </ml>
        <ml id="idp1013">val P_1013 = 1013;
          <layout>val P_1013 = 1013;</layout>
        </ml>
        <ml id="idp1014">val P_1014 = 1014;
          <layout>val P_1014 = 1014;</layout>
        </ml>
        <ml id="id1015">val P_1015 = 1015;
          <layout>val P_1015 = 1015;</layout>
        </ml>
        <ml id="idp1016">val P_1016 = 1016;
          <layout>val P_1016 = 1016;</layout>
        </ml>
        <ml id="idp1017">val P_1017 = 1017;
          <layout>val P_1017 = 1017;</layout>
        </ml>
        <ml id="idplow">val P_LOW = 10000;
          <layout>val P_LOW = 10000;</layout>
        </ml>
        <ml id="idp10001">val P_10001 = 10001;
          <layout>val P_10001 = 10001;</layout>
        </ml>
        <ml id="idp10002">val P_10002 = 10002;
          <layout>val P_10002 = 10002;</layout>
        </ml>
      </block>
      <block id="ID1">
        <id>Standard declarations</id>
        <color id="ID85042">
          <id>UNIT</id>
          <unit/>
          <layout>colset UNIT = unit;</layout>
        </color>
        <color id="ID4">
          <id>BOOL</id>
          <bool/>
        </color>
        <color id="ID3">
          <id>INT</id>
          <int/>
        </color>
        <color id="ID1412312409">
          <id>INTINF</id>
          <intinf/>
          <layout>colset INTINF = intinf;</layout>
        </color>
        <color id="ID1412312425">
          <id>TIME</id>
          <time/>
          <layout>colset TIME = time;</layout>
        </color>
        <color id="ID1412322990">
          <id>REAL</id>
          <real/>
          <layout>colset REAL = real;</layout>
        </color>
        <color id="ID5">
          <id>STRING</id>
          <string/>
          <layout>colset STRING = string;</layout>
        </color>
        <var id="ID1418136045">
          <type>
            <id>INT</id>
          </type>
          <id>p</id>
          <id>r</id>
          <id>n</id>
          <id>k</id>
          <layout>var p, r, n, k, a: INT;</layout>
        </var>
      </block>
    </globbox>
  </xsl:template>

  <xsl:template name="instances">
    <instances>
        <instance id="instancescheduler" page="scheduler">

            <xsl:for-each select="descendant::AsynchOp/List/ReacInstance">
                <instance id="instance{Opt/IdUse/@name}" trans="{@id}st1"/>
            </xsl:for-each>

            <xsl:for-each select="descendant::AsynchOp/List/ParallelBlock">
                <instance id="instance{Opt/IdUse/@name}" trans="{Opt/IdUse/@name}"/>
            </xsl:for-each>
        </instance>
    </instances>
  </xsl:template>

  <xsl:template name="options">
    <options>
      <option name="realtimestamp">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="fair_be">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="global_fairness">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="outputdirectory">
        <value>
          <text>&lt;same as model&gt;</text>
        </value>
      </option>
      <option name="extensions.10005.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10002.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10011.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10008.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10006.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10001.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10003.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10007.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10004.enable">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="extensions.10011.options.disable">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="extensions.10007.options.discover">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repavg">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="repciavg">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="repcount">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repfirstval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="replastval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repmax">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="repmin">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="repssquare">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repssqdev">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repstddev">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="repsum">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="repvariance">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="avg">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="ciavg">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="count">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="firstval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="lastval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="max">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="min">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="ssquare">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="ssqdev">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="stddev">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="sum">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="variance">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="firstupdate">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="interval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="lastupdate">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedavg">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="untimedciavg">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedcount">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="untimedfirstval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedlastval">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedmax">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="untimedmin">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="untimedssquare">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedssqdev">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedstddev">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
      <option name="untimedsum">
        <value>
          <boolean>true</boolean>
        </value>
      </option>
      <option name="untimedvariance">
        <value>
          <boolean>false</boolean>
        </value>
      </option>
    </options>
  </xsl:template>

  <xsl:template name="binders">
    <binders>
      <cpnbinder id="binderscheduler" x="283" y="53" width="2832" height="1025">
        <sheets>
          <cpnsheet id="ID2215" panx="0.000000" pany="0.000000" zoom="1.000000" instance="instancescheduler">
            <zorder>
              <position value="0"/>
            </zorder>
          </cpnsheet>
        </sheets>
        <zorder>
          <position value="0"/>
        </zorder>
      </cpnbinder>

      <xsl:for-each select="descendant::AsynchOp/List/ReacInstance">
        <cpnbinder id="binder{Opt/IdUse/@name}" x="283" y="53" width="2832" height="1025">
          <sheets>
            <cpnsheet id="sheet{Opt/IdUse/@name}" panx="0.000000" pany="0.000000" zoom="1.000000" instance="instance{Opt/IdUse/@name}">
              <zorder>
                <position value="0"/>
              </zorder>
            </cpnsheet>
          </sheets>
          <zorder>
            <position value="0"/>
          </zorder>
        </cpnbinder>
      </xsl:for-each>

      <xsl:for-each select="descendant::AsynchOp/List/ParallelBlock">
        <cpnbinder id="binder{Opt/IdUse/@name}" x="283" y="53" width="2832" height="1025">
          <sheets>
            <cpnsheet id="sheet{Opt/IdUse/@name}" panx="0.000000" pany="0.000000" zoom="1.000000" instance="instance{Opt/IdUse/@name}">
              <zorder>
                <position value="0"/>
              </zorder>
            </cpnsheet>
          </sheets>
          <zorder>
            <position value="0"/>
          </zorder>
        </cpnbinder>
      </xsl:for-each>
    </binders>
  </xsl:template>

  <xsl:template name="monitorblock">
    <monitorblock name="Monitors"/>
  </xsl:template>

  <xsl:template name="IndexNode">
    <IndexNode expanded="true">
      <IndexNode expanded="false"/>
      <IndexNode expanded="false"/>
      <IndexNode expanded="false">
        <IndexNode expanded="false"/>
        <IndexNode expanded="false"/>
        <IndexNode expanded="false"/>
        <IndexNode expanded="false"/>
        <IndexNode expanded="false">
          <IndexNode expanded="false">
            <IndexNode expanded="false">
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
            </IndexNode>
            <IndexNode expanded="false">
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
              <IndexNode expanded="false"/>
            </IndexNode>
          </IndexNode>
          <IndexNode expanded="false">
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
            <IndexNode expanded="false"/>
          </IndexNode>
        </IndexNode>
        <IndexNode expanded="false">
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
        </IndexNode>
        <IndexNode expanded="false">
          <IndexNode expanded="false"/>
        </IndexNode>
        <IndexNode expanded="false">
          <IndexNode expanded="false"/>
        </IndexNode>
      </IndexNode>
      <IndexNode expanded="true">
        <IndexNode expanded="false"/>
      </IndexNode>
      <IndexNode expanded="true">
        <IndexNode expanded="true">
          <IndexNode expanded="true"/>
          <IndexNode expanded="true"/>
          <IndexNode expanded="true"/>
        </IndexNode>
        <IndexNode expanded="true">
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="false"/>
          <IndexNode expanded="true"/>
          <IndexNode expanded="true"/>
        </IndexNode>
      </IndexNode>
      <IndexNode expanded="false"/>
      <IndexNode expanded="true"/>
    </IndexNode>
    <xsl:text>&nl;</xsl:text>
  </xsl:template>

</xsl:stylesheet>
