#!/usr/bin/env python3
"""High-precision diagnostics for SHARP_CUTOFF.md, not an interval proof.

Evaluates omitted Bessel tails by continued fractions and checks independent
direct Fourier sums, the asymptotic formula and the logarithmic window.
"""
from pathlib import Path
import json
import math
import mpmath as mp
import numpy as np

mp.mp.dps = 100


def rate(c):
    return c * mp.asinh(c) - mp.sqrt(1 + c*c) + 1


def amplitude(c):
    r = mp.exp(-mp.asinh(c))
    return 2 / ((1+r) * mp.sqrt(2*mp.pi*mp.sqrt(1+c*c)))


def tail_coefficients(x, m, count=430, padding=160):
    """a_j=I_(m+j)(x)/I_m(x), with a conservative positive-tail estimate.

    Initial ratio bounds and downward recurrence are analytic; evaluating them
    here in ordinary multiprecision arithmetic is not interval certification.
    """
    x = mp.mpf(x)
    top = m + count + padding
    lo, hi = mp.mpf(0), x/(2*(top+1))
    ratios = {}
    max_width = mp.mpf(0)
    for n in range(top-1, m-1, -1):
        lo, hi = x/(2*(n+1)+x*hi), x/(2*(n+1)+x*lo)
        if n < m+count:
            ratios[n] = (lo+hi)/2
            max_width = max(max_width, hi-lo)
    direct_ratio = mp.besseli(m+1, x)/mp.besseli(m, x)
    assert abs(ratios[m]-direct_ratio) < mp.mpf('1e-85')
    a = [mp.mpf(1)]
    for j in range(1, count):
        a.append(a[-1]*ratios[m+j-1])
    first_omitted = a[-1]*ratios[m+count-1]
    q = x/(2*(m+count+1))
    assert q < 1
    remainder = first_omitted/(1-q)
    alternating = mp.fsum(((-1)**j)*v for j, v in enumerate(a))
    assert alternating > 0
    assert remainder < mp.mpf('1e-80')
    return a, alternating, remainder, max_width


def check_case(x, m, sample_angles=True):
    x = mp.mpf(x)
    c = m/x
    a, alternating, remainder, width = tail_coefficients(x, m)
    log_exact = mp.log(2*mp.exp(-x)*mp.besseli(m,x)*alternating) + 2*x
    log_prediction = mp.log(amplitude(c))-mp.log(x)/2+x*(2-rate(c))
    ratio = mp.exp(log_exact-log_prediction)
    sampled_max = 1.0
    if sample_angles:
        # A sampled diagnostic only. The note proves the all-angle statement.
        theta = np.linspace(-np.pi, np.pi, 8193)
        coeff = np.array([float(v) for v in a])
        fourier_tail = np.polynomial.polynomial.polyval(np.exp(1j*theta), coeff)
        normalized = np.abs(np.real(np.exp(1j*m*theta)*fourier_tail))
        normalized *= np.exp(-float(x)*(1+np.cos(theta))) / float(alternating)
        sampled_max = float(np.max(normalized))
        assert sampled_max <= 1+2e-10
    return {
        'x': float(x), 'K': m-1, 'first_omitted_slope': float(c),
        'log_relative_error_at_pi': mp.nstr(log_exact,40),
        'ratio_exact_pi_to_asymptotic': float(ratio),
        'sampled_max_error_divided_by_pi_error': sampled_max,
        'relative_tail_remainder_bound': mp.nstr(remainder,8),
        'computed_ratio_bracket_width': mp.nstr(width,8),
    }


def main():
    critical = mp.findroot(lambda c: rate(c)-2, (2,3))
    tilt = mp.asinh(critical)
    astar = amplitude(critical)
    cases = []
    for slope in [mp.mpf('.6'),mp.mpf(1),mp.mpf('2.1'),critical,mp.mpf('2.4')]:
        group=[]
        for x in [20,80,320,1280]:
            m=int(mp.ceil(slope*x))
            row=check_case(x,m)
            row['target_slope']=mp.nstr(slope,30)
            group.append(row)
        assert abs(group[-1]['ratio_exact_pi_to_asymptotic']-1) < .002
        assert abs(group[-1]['ratio_exact_pi_to_asymptotic']-1) < abs(group[0]['ratio_exact_pi_to_asymptotic']-1)
        cases.extend(group)

    window=[]
    for x in [40,160,640,2560]:
        center=critical*x-mp.log(x)/(2*tilt)
        m=int(mp.ceil(center))
        s=mp.mpf(m)-center
        row=check_case(x,m)
        limiting=astar*mp.exp(-tilt*s)
        ratio=mp.exp(mp.mpf(row['log_relative_error_at_pi']))/limiting
        row.update({'rounding_shift_s':float(s), 'window_prediction':float(limiting),
                    'ratio_exact_pi_to_window':float(ratio)})
        window.append(row)
    assert abs(window[-1]['ratio_exact_pi_to_window']-1) < .005

    direct_checks=[]
    for x,K in [(2,1),(20,15),(20,43),(40,90)]:
        x=mp.mpf(x)
        truncated=mp.exp(-x)*(mp.besseli(0,x)+2*mp.fsum(((-1)**q)*mp.besseli(q,x) for q in range(1,K+1)))
        direct=truncated/mp.exp(-2*x)-1
        _,alt,_,_=tail_coefficients(x,K+1)
        stable=((-1)**K)*2*mp.exp(x)*mp.besseli(K+1,x)*alt
        residual=abs(direct-stable)/max(1,abs(stable))
        assert residual < mp.mpf('1e-55')
        direct_checks.append({'x':float(x),'K':K,'signed_relative_error':mp.nstr(stable,35),
                              'scaled_direct_tail_disagreement':mp.nstr(residual,8)})

    result={
        'status':'passed',
        'scope':'Skellam model cutoff diagnostics; no full-QCD or strong-CP solution',
        'precision_decimal_digits':mp.mp.dps,
        'critical_slope':mp.nstr(critical,70),
        'critical_tilt':mp.nstr(tilt,70),
        'critical_amplitude':mp.nstr(astar,70),
        'log_window_coefficient':mp.nstr(1/(2*tilt),70),
        'slope_cases':cases, 'critical_window_cases':window,
        'independent_direct_sum_checks':direct_checks,
        'limitations':['Ordinary multiprecision arithmetic, not interval certification.',
                      'Angle sampling is diagnostic; all-angle asymptotic is proved in the note.',
                      'Finite checks do not prove asymptotic or full physical claims.'],
    }
    out=Path(__file__).with_name('sharp_cutoff_results.json')
    out.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:result[k] for k in ['status','critical_slope','critical_tilt','critical_amplitude']},indent=2))
    print(f'Checked {len(cases)} slope cases, {len(window)} window cases and {len(direct_checks)} direct sums.')


if __name__ == '__main__':
    main()
