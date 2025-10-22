from setuptools import setup, find_packages

setup(
    name='jaxeda',
    version='0.1.0',
    author='Jules',
    author_email='jules@example.com',
    description='A JAX-based library for electronic design automation, converted from PyEDA.',
    long_description=open('README.md').read(),
    long_description_content_type='text/markdown',
    url='https://github.com/example/jaxeda',
    packages=find_packages(),
    install_requires=[
        'jax',
        'jaxlib',
    ],
    classifiers=[
        'Development Status :: 3 - Alpha',
        'Intended Audience :: Science/Research',
        'License :: OSI Approved :: MIT License',
        'Programming Language :: Python :: 3',
        'Programming Language :: Python :: 3.13',
        'Topic :: Scientific/Engineering :: Electronic Design Automation (EDA)',
    ],
)
